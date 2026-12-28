// Checks that a page's previews come from a slow server, too.
//
// Every preview is an app in a frame of its own and loads its look in some 500 pieces of code. Chrome allows a page so
// many open requests, about 1300, and refuses the rest: a page of three previews that all ask at once has more, and a
// preview that misses a piece says that it could not be loaded. So the previews of a page load their look in turn
// (site/examples/lib/in_turn.dart).
//
// The page with the most previews is opened
// - from a server that takes DELAY_MS for a piece: at no time more pieces than MOST are asked for, none is refused, the
//   preview in sight is first, and every one shows its example;
// - with a piece of the first preview that never comes: the others show their examples all the same, and so does the
//   same page in another tab, which doesn't wait for this one;
// - with a piece that fails: every preview says so, and shows its example after Retry.
//
// Usage, from the repository root, after `bash site/tool/build.sh` (page_layout_test.mjs says how to install the browser):
//
//   python3 site/tool/serve.py &
//   node site/tool/slow_server_test.mjs [--base URL] [--look clay] [--browser path/to/chrome]
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    look: {type: 'string', default: 'clay'},
    browser: {type: 'string'},
  },
});
const base = args.base.endsWith('/') ? args.base : args.base + '/';
const DELAY_MS = 400;
// More than one look's pieces, less than two looks'.
const MOST = 800;
const SHOWN_MS = 90000;
// What a preview may wait for one that hangs (in_turn.dart: 10 s each), and its own start.
const PAST_A_HANG_MS = 40000;

const components = new URL('../examples/lib/components/', import.meta.url);
const previews = page => {
  const dir = new URL(`${page}/${args.look}/`, components);
  return fs.existsSync(dir) ? fs.readdirSync(dir).filter(file => file.endsWith('.dart')).length : 0;
};
const page = fs.readdirSync(components).sort((a, b) => previews(b) - previews(a))[0];

const browser = await chromium.launch({...(args.browser ? {executablePath: args.browser} : {})});
const faults = [];

// The page in a new tab of [context], its pieces answered by [answer].
async function open(context, answer) {
  const tab = await context.newPage();
  await tab.route(/\.part\.js/, answer);
  await tab.goto(`${base}${page}/${args.look}/?a11y=1`);
  await tab.waitForSelector('.example iframe', {state: 'attached'});
  const frames = tab.locator('.example iframe');
  const count = await frames.count();
  return {tab, count, frame: i => frames.nth(i).contentFrame()};
}

// When preview [i] shows its example, in milliseconds from [since]; null when it doesn't in [within].
const shown = ({frame}, i, within, since = Date.now()) => frame(i).locator('[flt-semantics-identifier^="specimen-"]')
  .waitFor({state: 'attached', timeout: within}).then(() => Date.now() - since, () => null);

const context = () => browser.newContext({viewport: {width: 1440, height: 900}});
const slow = ms => new Promise(resolve => setTimeout(resolve, ms));

{
  const c = await context();
  let asked = 0, most = 0, refused = 0;
  c.on('request', request => {
    if (/\.part\.js/.test(request.url())) most = Math.max(most, ++asked);
  });
  c.on('requestfinished', request => {
    if (/\.part\.js/.test(request.url())) asked--;
  });
  c.on('requestfailed', () => refused++);
  const it = await open(c, async route => {
    await slow(DELAY_MS);
    await route.continue();
  });
  const since = Date.now();
  const at = await Promise.all(Array.from({length: it.count}, (_, i) => shown(it, i, SHOWN_MS, since)));
  if (most > MOST) faults.push(`${most} pieces are asked for at once, at most ${MOST}`);
  if (refused) faults.push(`${refused} requests are refused`);
  at.forEach((ms, i) => {
    if (ms === null) faults.push(`a slow server: preview ${i + 1} doesn't show its example`);
    else if (ms < at[0]) faults.push(`a slow server: preview ${i + 1} comes before the one in sight`);
  });
  console.log(`a slow server: ${it.count} previews of ${page}, ${args.look}, ${most} pieces at once at most, shown after ${at.join(', ')} ms`);
  await c.close();
}
{
  const c = await context();
  let first = true;
  const it = await open(c, async route => {
    // One never comes.
    if (first) first = false;
    else await route.continue();
  });
  const other = await open(c, route => route.continue());
  const [there, ...rest] = await Promise.all([
    shown(other, 0, 8000),
    ...Array.from({length: it.count - 1}, (_, i) => shown(it, i + 1, PAST_A_HANG_MS)),
  ]);
  if (there === null) faults.push('a piece that never comes: another tab waits for it');
  rest.forEach((ms, i) => {
    if (ms === null) faults.push(`a piece that never comes: preview ${i + 2} waits for it`);
  });
  console.log(`a piece that never comes: the other previews shown after ${rest.join(', ')} ms, another tab's after ${there} ms`);
  await c.close();
}
{
  const c = await context();
  let broken = true;
  const it = await open(c, async route => {
    if (broken) await route.abort();
    else await route.continue();
  });
  for (let i = 0; i < it.count; i++) {
    const retry = it.frame(i).getByText('Retry');
    if (!await retry.waitFor({state: 'attached', timeout: SHOWN_MS}).then(() => true, () => false)) {
      faults.push(`a piece that fails: preview ${i + 1} doesn't offer Retry`);
    }
  }
  broken = false;
  for (let i = 0; i < it.count; i++) {
    // As a screen reader presses it.
    await it.frame(i).getByText('Retry').evaluate(button => button.click()).catch(() => {});
    if (await shown(it, i, SHOWN_MS) === null) faults.push(`a piece that fails: preview ${i + 1} is still without its example after Retry`);
  }
  console.log(`a piece that fails: ${it.count} previews tried again`);
  await c.close();
}
await browser.close();
for (const fault of faults) console.log(`FAULT ${fault}`);
process.exitCode = faults.length ? 1 : 0;
