// Checks what a phone's keyboard does to Stint opened by itself: the app hears of it and moves its field over it, and the
// browser has no reason to push the page. The browser is Chromium as a phone; no keyboard comes in one without a screen,
// so the page is told of it as a phone's browser tells it: the part that can be seen is lower than the page.
//
// - Without a width in its address the app fills the page, with one it has an element that wide.
// - As the keyboard comes, a message's field stands whole over it. As it goes, the field is back in its place.
// - The page behind the app has the app's own colour, light and dark.
//
//   python3 site/tool/serve.py --port 8000 &
//   node site/tool/phone_keyboard_test.mjs [--base http://127.0.0.1:8000/docs/] [--browser <path>] [--looks a,b]
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium, devices} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    browser: {type: 'string'},
    looks: {type: 'string', default: 'liquid_glass,frosted,material'},
  },
});
const looks = JSON.parse(fs.readFileSync(new URL('../looks.json', import.meta.url), 'utf8'));
const KEYBOARD = 330;
const problems = [];

const browser = await chromium.launch(args.browser ? {executablePath: args.browser} : {});
const context = await browser.newContext({...devices['Pixel 7'], viewport: {width: 402, height: 780}, deviceScaleFactor: 1});
await context.addInitScript(() => {
  let keyboard = 0;
  const own = Object.getOwnPropertyDescriptor(VisualViewport.prototype, 'height').get;
  Object.defineProperty(visualViewport, 'height', {get: () => own.call(visualViewport) - keyboard});
  window.keyboard = height => {
    keyboard = height;
    visualViewport.dispatchEvent(new Event('resize'));
  };
});

async function open(look, address) {
  const page = await context.newPage();
  await page.goto(args.base + (looks[look].wasm ? 'examples-wasm/' : 'examples/') + '?stint=' + look + '&a11y=1&page=chat&' + address);
  await page.locator('textarea, input').first().waitFor({state: 'attached', timeout: 60000});
  await page.waitForTimeout(1500);
  return page;
}
const filled = page => page.evaluate(() => document.body.getAttribute('flt-embedding') === 'full-page');

for (const look of args.looks.split(',')) {
  const wrong = what => problems.push(look + ': ' + what);

  for (const theme of ['light', 'dark']) {
    const page = await open(look, 'theme=' + theme);
    if (!await filled(page)) wrong('the app does not fill the page');
    const field = page.locator('textarea, input').last();
    const box = async () => {
      const {y, height} = await field.boundingBox();
      return {top: Math.round(y), foot: Math.round(y + height)};
    };
    const rest = await box();
    await field.tap();
    await page.evaluate(height => window.keyboard(height), KEYBOARD);
    await page.waitForTimeout(900);
    const typing = await box();
    if (typing.foot > 780 - KEYBOARD || typing.top < 0) {
      wrong(theme + ': under the keyboard, which begins at ' + (780 - KEYBOARD) + ': the field is ' + typing.top + ' to ' + typing.foot);
    }
    await page.evaluate(() => {
      document.activeElement.blur();
      window.keyboard(0);
    });
    await page.waitForTimeout(900);
    const after = await box();
    if (Math.abs(after.top - rest.top) > 1) wrong(theme + ': the keyboard gone, the field is at ' + after.top + ', not at ' + rest.top);

    const [ground, scheme] = await page.evaluate(() => [getComputedStyle(document.documentElement).backgroundColor,
      document.documentElement.style.colorScheme]);
    const light = ground.match(/^rgb\((\d+), (\d+), (\d+)\)$/)?.slice(1).reduce((sum, part) => sum + Number(part), 0) > 384;
    if (!ground.startsWith('rgb(') || light !== (theme === 'light') || scheme !== theme) wrong(theme + ': the page is ' + ground + ', ' + scheme);
    await page.close();
  }

  const page = await open(look, 'theme=light#/?width=390');
  const width = await page.evaluate(() => document.querySelector('#preview')?.getBoundingClientRect().width);
  if (await filled(page) || width !== 390) wrong('asked for a width of 390 the app has ' + width);
  await page.close();
}
await browser.close();

for (const problem of problems) console.error(problem);
if (problems.length) process.exit(1);
console.log('ok');
