// Checks that the addresses of a look that has no new versions (site/discontinued.json) still answer and lead somewhere:
// its own page and its presets' say what became of it, a component's page in it leads to the component, and a link that
// asks for it opens its page in another look. None of them logs an error, and the texts say the same.
//
// Its packages give <look>/, beside docs/, as their home page. That is there only in the commit that site/tool/pages.sh
// makes: --commit, with that commit served, checks it too.
//
// Usage, from the repository root, after `bash site/tool/build.sh`:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium-headless-shell
//   python3 site/tool/serve.py &
//   node site/tool/old_addresses_test.mjs [--base URL] [--commit] [--browser path/to/chrome]
//
// It exits with 1 when an address leads elsewhere, and prints each.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    commit: {type: 'boolean', default: false},
    browser: {type: 'string'},
  },
});
const base = args.base.endsWith('/') ? args.base : args.base + '/';
const site = new URL('../', import.meta.url);
const gone = JSON.parse(fs.readFileSync(new URL('discontinued.json', site)));
const looks = Object.keys(JSON.parse(fs.readFileSync(new URL('looks.json', site))));

const browser = await chromium.launch({executablePath: args.browser});
let checks = 0;
const faults = [];
for (const [look, {name, presets}] of Object.entries(gone)) {
  const own = {to: `looks/${look}/`, title: `${name} is discontinued`};
  const addresses = [
    [`looks/${look}/`, own],
    ...(args.commit ? [[`../${look}/`, own]] : []),
    ...presets.map(preset => [`presets/${look}/${preset}/`, own]),
    [`button/${look}/`, {to: 'button/'}],
    [`date-picker/${look}/?theme=night`, {to: 'date-picker/'}],
    [`button/?look=${look}`, {to: 'button/'}],
    [`stint/?look=${look}`, {to: 'stint/'}],
  ];
  for (const [address, {to, title}] of addresses) {
    checks++;
    // A browser that last had the look on the site.
    const context = await browser.newContext({viewport: {width: 1440, height: 900}});
    await context.addInitScript(id => localStorage.setItem('flutter-design-systems.look', id), look);
    const page = await context.newPage();
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    page.on('console', message => {
      if (message.type() === 'error') errors.push(`${message.text()} ${message.location().url}`);
    });
    const fault = said => faults.push(`${address}: ${said}`);
    const answer = await page.request.get(base + address);
    if (!answer.ok()) fault(`answers ${answer.status()}`);
    await page.goto(base + address);
    const landed = await page.waitForURL(url => (url.origin + url.pathname) === base + to, {timeout: 10000})
      .then(() => true, () => false);
    if (!landed) fault(`leads to ${page.url()}, not to ${to}`);
    await page.waitForLoadState('load');
    const heading = (await page.locator('h1').first().textContent()).trim();
    if (heading === 'Page not found') fault('ends on "Page not found"');
    if (title && heading !== title) fault(`says "${heading}", not "${title}"`);
    if (!title) {
      const chosen = await page.evaluate(ids => [...document.querySelectorAll('select')].map(s => s.value)
        .find(value => ids.includes(value)), [...looks, look]);
      if (!chosen || chosen === look) fault(`shows the look ${chosen}`);
    }
    for (const error of errors) fault(error);
    await context.close();
  }
  for (const text of [`looks/${look}.md`, `index/${look}.md`, ...presets.map(preset => `presets/${look}/${preset}.md`), `button/${look}.md`]) {
    checks++;
    const answer = await fetch(base + text);
    if (!answer.ok) faults.push(`${text}: answers ${answer.status}`);
    else if (!(await answer.text()).includes('is discontinued')) faults.push(`${text}: doesn't say so`);
  }
}
await browser.close();
for (const fault of faults) console.log(fault);
console.log(`${checks} old addresses, ${faults.length || 'no'} faults`);
process.exit(faults.length ? 1 : 0);
