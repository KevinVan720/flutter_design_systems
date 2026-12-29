// Adjust in a browser, on the built site: a slider starts from its style's own value, reaches the running app in place, stands
// in the address and in the code to copy, and is there again after a reload and after another look.
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium-headless-shell
//   python3 site/tool/serve.py &
//   node site/tool/adjust_page_test.mjs [--base http://127.0.0.1:8000/docs/] [--browser path/to/chrome]
import {strict as assert} from 'node:assert';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({options: {
  base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
  browser: {type: 'string'},
}});
const browser = await chromium.launch(args.browser ? {executablePath: args.browser} : {});
const faults = [];
let checks = 0;

async function check(name, url, options, act) {
  const context = await browser.newContext({viewport: {width: 1440, height: 1000}, permissions: ['clipboard-read', 'clipboard-write'], ...options});
  const page = await context.newPage();
  page.on('pageerror', error => faults.push(name + ': ' + error.message));
  // What the app in the page has answered last.
  await page.addInitScript(() => {
    addEventListener('message', event => {
      if (event.data?.type === 'stint-settings') window.told = event.data.params;
    });
  });
  try {
    await page.goto(args.base + url);
    await act(page);
    checks++;
  } catch (error) {
    faults.push(name + ': ' + error.message.split('\n').slice(0, 6).join(' '));
  }
  await context.close();
}
const slider = (page, id) => page.locator('#adjust [data-setting="' + id + '"]');
const words = async (page, id) => await slider(page, id).getAttribute('aria-valuetext');
const adjusted = page => new URL(page.url()).searchParams.get('adjust');
const told = (page, text) => page.waitForFunction(text => window.told?.adjust === text, text, {timeout: 60000});
async function press(page, id, key, times = 1) {
  await slider(page, id).focus();
  for (let i = 0; i < times; i++) await page.keyboard.press(key);
}
async function copied(page) {
  await page.click('#adjust .copy');
  await page.waitForFunction(() => document.querySelector('#adjust .copy').textContent === 'Copied');
  return page.evaluate(() => navigator.clipboard.readText());
}

await check('Stint: a slider changes the running app', 'stint/?look=sketch&preset=marker', {}, async page => {
  await told(page, '');
  assert.equal(await words(page, 'wobble'), '60%', 'Marker’s own value');
  assert.equal(await slider(page, 'hatch').isVisible(), false, 'a flat fill has no hatching');
  await page.click('#adjust [data-setting="pattern"] [data-value="dots"]');
  await told(page, 'pattern-dots');
  assert.equal(await slider(page, 'hatch').isVisible(), true);
  assert.match(await copied(page), /hatch: theme\.effects\.hatch\.copyWith\(\s*pattern: SketchHatchPattern\.dots/);
  await page.click('.adjust-reset');
  await told(page, '');
  const app = page.frameLocator('iframe').locator('body');
  await app.evaluate(body => { body.dataset.kept = 'yes'; });
  await press(page, 'wobble', 'ArrowRight', 3);
  await press(page, 'corner', 'Home');
  await told(page, 'wobble-90_corner-0');
  assert.equal(await app.getAttribute('data-kept'), 'yes', 'the app was loaded again');
  assert.equal(adjusted(page), 'wobble-90_corner-0');
  const code = await copied(page);
  assert.match(code, /adjusted\(themeFor\(Brightness\.light\)\)/);
  assert.match(code, /effects: theme\.effects\.copyWith\(wobble: 0\.9\)/);
  await page.reload();
  await told(page, 'wobble-90_corner-0');
  assert.equal(await words(page, 'wobble'), '90%', 'after a reload');
  await page.click('.adjust-reset');
  await told(page, '');
  assert.equal(await words(page, 'wobble'), '60%', 'after Reset');
  assert.equal(adjusted(page), null);
  assert.equal(await page.locator('.adjust-reset').isVisible(), false);
  assert.doesNotMatch(await copied(page), /adjusted/);
});

await check('Stint: a style brings its own, another look its own, and the first comes back', 'stint/?look=sketch&preset=default', {}, async page => {
  await told(page, '');
  await press(page, 'curve', 'End');
  await told(page, 'curve-100');
  await page.selectOption('#look', 'minimal');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="border"]'));
  assert.equal(adjusted(page), null, 'Minimal takes over what was changed in Sketch');
  assert.equal(await words(page, 'corner'), '8 px');
  await page.selectOption('#look', 'sketch');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="curve"]'));
  assert.equal(await words(page, 'curve'), '100%', 'Sketch as it was left');
  await told(page, 'curve-100');
  await page.click('[data-set="preset"] [data-value="print_hand"]');
  await told(page, '');
  assert.equal(await words(page, 'curve'), '60%', 'Print hand’s own');
  assert.equal(await words(page, 'corner'), '6 px');
});

await check('Stint: Liquid Glass, with a style of one’s own in the code', 'stint/?look=liquid_glass&preset=ice', {}, async page => {
  await told(page, '');
  assert.equal(await words(page, 'move'), 'Stiff');
  const ground = () => page.locator('#adjust [data-setting="behind"] [aria-checked="true"]').textContent();
  assert.equal(await ground(), 'Plain');
  await press(page, 'tint', 'Home');
  assert.equal(await words(page, 'tint'), 'Clear');
  assert.equal(await ground(), 'Photo', 'the first change goes over the photograph');
  assert.equal(adjusted(page), 'tint-0_behind-photo');
  await page.click('#adjust [data-setting="behind"] [data-value="plain"]');
  await press(page, 'bend', 'ArrowRight');
  const code = await copied(page);
  assert.match(code, /tintAmount: -1/);
  assert.match(code, /thickness: 0\.6/);
  assert.match(code, /feel: GlassStyle\.ice\.feel/);
  assert.doesNotMatch(code, /photo/i);
  assert.equal(await ground(), 'Plain', 'as it was chosen');
  await page.click('.adjust-reset');
  assert.equal(adjusted(page), null);
});

await check('Stint on a phone: the drawer steps aside for the slider', 'stint/?look=sketch', {viewport: {width: 402, height: 874}, hasTouch: true, isMobile: true}, async page => {
  await told(page, '');
  await page.click('#customise');
  await slider(page, 'wobble').scrollIntoViewIfNeeded();
  await page.waitForTimeout(400);
  const {x, y, width, height} = await slider(page, 'wobble').boundingBox();
  const finger = await page.context().newCDPSession(page);
  const touch = (type, at) => finger.send('Input.dispatchTouchEvent', {type, touchPoints: type === 'touchEnd' ? [] : [{x: at, y: y + height / 2}]});
  await touch('touchStart', x + width / 2);
  for (let i = 1; i <= 8; i++) await touch('touchMove', x + width / 2 + i * width / 20);
  assert.equal(await page.locator('#settings-title').isVisible(), false, 'the drawer still covers the app');
  assert.equal(await slider(page, 'wobble').isVisible(), true);
  await touch('touchEnd');
  assert.equal(await page.locator('#settings-title').isVisible(), true, 'the drawer is gone');
  assert.notEqual(adjusted(page), null);
});

await check('A component’s page: in place, without a step in the history', 'button/sketch/', {}, async page => {
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="wobble"]'));
  assert.equal(await page.locator('#adjust .adjust-rows').isVisible(), false, 'folded at first');
  assert.match(await page.locator('.adjust-count').textContent(), /^Line wobble, Line curve/);
  await page.click('#adjust summary');
  const [frame, steps] = [await page.locator('iframe').first().elementHandle(), await page.evaluate(() => history.length)];
  await (await frame.contentFrame()).evaluate(() => { document.body.dataset.kept = 'yes'; });
  const box = await slider(page, 'corner').boundingBox();
  await page.mouse.move(box.x + 8, box.y + box.height / 2);
  await page.mouse.down();
  for (let i = 1; i <= 20; i++) await page.mouse.move(box.x + 8 + i * (box.width - 16) / 20, box.y + box.height / 2);
  await page.mouse.up();
  await page.waitForTimeout(300);
  const at = await (await frame.contentFrame()).evaluate(() => [location.hash, document.body.dataset.kept]);
  assert.match(at[0], /adjust=corner-14/);
  assert.equal(at[1], 'yes', 'the example was loaded again');
  assert.equal(await page.evaluate(() => history.length), steps, 'steps in the history');
  assert.equal(adjusted(page), 'corner-14');
  assert.equal(await page.locator('.adjust-count').textContent(), '1 changed');
  assert.match(await copied(page), /corners\.copyWith\(/);
  assert.match(await page.locator('a[href*="stint/"][data-follow-look]').first().getAttribute('href'), /adjust=corner-14/);
});

await check('What an address names and the look doesn’t have is dropped', 'stint/?look=minimal&adjust=corners-24_corner-999_border-2', {}, async page => {
  await page.waitForFunction(() => new URL(location).searchParams.get('adjust') === 'border-2');
  await told(page, 'border-2');
  assert.equal(await words(page, 'border'), '2 px');
  for (const address of ['stint/?look=minimal&adjust=corners-24', 'stint/?look=ledger&adjust=corner-4', 'card/minimal/?adjust=corners-24', 'presets/minimal/bento/?adjust=corners-24']) {
    await page.goto(args.base + address);
    await page.waitForFunction(() => !new URL(location).searchParams.has('adjust'), null, {timeout: 20000}).catch(() => { throw new Error(address + ' keeps it'); });
    assert.equal(await page.locator('.adjust-reset').isVisible(), false, address);
  }
});

await check('A component’s page shows only the settings that are seen there', 'button/minimal/', {}, async page => {
  const shown = () => page.locator('#adjust .adjust-row:visible [data-setting]').evaluateAll(all => all.map(one => one.dataset.setting));
  const under = id => page.locator('#adjust .adjust-row:has([data-setting="' + id + '"]) small');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="corner"]'));
  assert.equal(await page.locator('.adjust-count').textContent(), 'Corner radius, Border thickness');
  await page.click('#adjust summary');
  assert.deepEqual(await shown(), ['corner', 'border']);
  // What is changed elsewhere stays, to be taken back.
  await page.goto(args.base + 'button/minimal/?adjust=shadow-off');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="shadow"]'));
  await page.click('#adjust summary');
  assert.deepEqual(await shown(), ['corner', 'border', 'shadow']);
  assert.equal(await under('shadow').textContent(), 'Not seen on this page');
  assert.match(await copied(page), /MinimalElevation\.none/);
  await page.click('.adjust-reset');
  assert.deepEqual(await shown(), ['corner', 'border']);
  // A dialog's shadow is seen once it is open, and in the light alone.
  await page.goto(args.base + 'dialog/minimal/');
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="shadow"]'));
  await page.click('#adjust summary');
  assert.equal(await under('shadow').textContent(), 'Once it is open');
  await page.click('.example [data-setting="theme"]');
  assert.equal(await slider(page, 'shadow').isVisible(), false, 'nobody sees a shadow in the dark');
});

await check('What stands behind the glass is offered beside what is seen, without a word under it', 'slider/liquid_glass/', {}, async page => {
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="behind"]'));
  await page.click('#adjust summary');
  const under = id => page.locator('#adjust .adjust-row:has([data-setting="' + id + '"]) small');
  assert.equal(await under('bend').textContent(), 'While it is pressed');
  assert.equal(await under('behind').isVisible(), false);
  // Where nothing is seen it isn't offered alone.
  await page.goto(args.base + 'toggle-group/liquid_glass/');
  await page.waitForTimeout(1500);
  assert.equal(await page.locator('#adjust').isVisible(), false);
});

// Every slider in the dock, and the example above it.
const docked = async (page, picture) => {
  const at = await page.evaluate(picture => {
    const box = selector => document.querySelector(selector).getBoundingClientRect();
    const [dock, seen, bar] = [box('.docked'), box(picture), box('.docked .adjust-done')];
    return {over: Math.round(dock.top - Math.max(seen.top, 56)), of: Math.round(seen.height), foot: Math.round(innerHeight - dock.bottom), bar: bar.bottom <= innerHeight};
  }, picture);
  assert.ok(at.over >= Math.min(at.of, 220) && at.foot === 0 && at.bar, JSON.stringify(at));
};
for (const [where, viewport] of [['on a phone', {width: 402, height: 874}], ['in a low window', {width: 1366, height: 650}]]) {
  const touch = viewport.width < 500;
  await check('A component’s page ' + where + ': the sliders dock under the example', 'button/sketch/', {viewport, hasTouch: touch, isMobile: touch}, async page => {
    await page.waitForFunction(() => document.querySelector('#adjust [data-setting="wobble"]'));
    await page.click('#adjust summary');
    await page.waitForTimeout(300);
    await docked(page, '.viewport');
    assert.equal(await page.locator('.docked h2').textContent(), 'Adjust');
    await press(page, 'wobble', 'Home');
    assert.equal(await page.locator('.docked .sg-head .adjust-reset').isVisible(), true);
    await page.keyboard.press('Escape');
    assert.equal(await page.locator('.docked').count(), 0, 'Escape leaves the dock');
    assert.equal(await page.evaluate(() => document.activeElement.tagName), 'SUMMARY');
    assert.equal(await page.locator('.adjust-count').textContent(), '1 changed');
  });
}

await check('A preset’s page on a phone: the sliders dock under the picture', 'presets/sketch/marker/', {viewport: {width: 402, height: 874}, hasTouch: true, isMobile: true}, async page => {
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="wobble"]'));
  assert.equal(await page.locator('#adjust').isVisible(), false, 'the sliders stand under the picture, out of sight');
  await page.click('.adjust-open');
  await page.waitForTimeout(300);
  await docked(page, '.preset-frame');
  await press(page, 'corner', 'Home');
  await page.click('.adjust-done');
  assert.equal(await page.locator('#adjust').isVisible(), false);
  assert.equal(await page.locator('.adjust-open').textContent(), 'Adjust, 1 changed');
});

await check('Stint’s device and light or dark stand over the app where there is room', 'stint/?look=sketch', {viewport: {width: 1024, height: 768}}, async page => {
  await told(page, '');
  await page.click('.stint-bar [data-set="theme"] [data-value="night"]');
  await page.waitForFunction(() => window.told.theme === 'night');
  await page.setViewportSize({width: 1000, height: 768});
  await page.click('#customise');
  assert.equal(await page.locator('#settings [data-set="theme"] [aria-checked="true"]').textContent(), 'Dark');
  assert.equal(await page.locator('#settings [data-set="width"]').isVisible(), true);
});

await check('A preset’s page: its code changes along', 'presets/minimal/bento/', {}, async page => {
  await page.waitForFunction(() => document.querySelector('#adjust [data-setting="corner"]'));
  const own = await page.locator('.preset-code code').textContent();
  assert.doesNotMatch(own, /adjusted/);
  await page.click('#adjust [data-setting="shadow"]');
  await page.waitForFunction(() => document.querySelector('.preset-code code').textContent.includes('elevation: MinimalElevation.none'));
  assert.match(await page.locator('a[data-stint]').getAttribute('href'), /adjust=shadow-off/);
  await page.click('.adjust-reset');
  await page.waitForTimeout(100);
  assert.equal(await page.locator('.preset-code code').textContent(), own);
});

await browser.close();
console.log(checks + ' checks passed');
if (faults.length) {
  console.log(faults.join('\n'));
  process.exit(1);
}
