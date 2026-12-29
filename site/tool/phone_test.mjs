// The phone on the Stint page and its keyboard: what the page draws and what the app makes of it. page_layout_test.mjs
// runs these checks under the name phone. The app's own side is in site/examples/test/stint_phone_test.dart.
//
// - Wherever its place has room the phone stands in the middle of it, whole, never over full size and never under half
//   of it, in the phone's proportions: from a wide screen to a narrow window with a mouse, and on a tablet.
// - Where there is no room, on a phone itself, on a component's page and in the full app there is none. The place keeps its
//   size from the one to the other, and the app goes on running.
// - The app keeps clear of the status bar, and of the home bar and the keyboard.
// - A press on a field brings the keyboard up; its keys type, shift is for one letter, delete takes one away, return is
//   the field's own, and leaving the field takes the keyboard down.
// - The Keyboard switch works while a field has the focus, and the address keeps it.
// - The phone's signs make room for the island that HyperOS grows, and have their place back on Today.
// - In a narrow window the switch is in the drawer, under Device. Without a mouse there is neither it nor the keyboard.
const SCREEN = {width: 402, height: 874};
const KEYS_TOP = 546;
const LOOK = 'frosted';
const near = (a, b, by = 1) => Math.abs(a - b) <= by;

const app = page => page.frameLocator('#study iframe');

// Waits until the app has built what a screen reader reads.
const ready = page => app(page).locator('flt-semantics[role="button"]').first().waitFor({state: 'attached', timeout: 60000});

// The boxes of what can be pressed, in the phone's own points.
const controls = page => app(page).locator('flt-semantics[role="button"], flt-semantics[role="tab"], input, textarea')
  .evaluateAll(all => all.map(one => {
    const {top, bottom, width} = one.getBoundingClientRect();
    return {top, bottom, width, field: one.matches('input, textarea')};
  }).filter(box => box.width));

// Until the keyboard has come all the way up or down.
const settled = (page, up) => page.waitForFunction(at => window.keyboardAt === at, up ? 328 : 0).then(() => true, () => false);

// The parts of the check, each with what it finds wrong told to [wrong].
const parts = {
  size: async (open, wrong) => {
    for (const [width, height, touch] of [[2560, 1300], [1920, 1080], [1440, 900], [1366, 650], [1200, 900], [1190, 900], [1000, 900],
      [820, 1000], [700, 900], [640, 900], [520, 900], [820, 1180, true]]) {
      const page = await open(width, 'width=390&page=tasks&a11y=1', {height, touch});
      await ready(page);
      if (!await page.locator('.phone-body').isVisible()) {
        wrong('at ' + width + ' there is none');
        continue;
      }
      const {place, body, screen} = await page.evaluate(() => {
        const box = element => {
          const {left, top, width, height} = document.querySelector(element).getBoundingClientRect();
          return {left, top, width, height};
        };
        return {place: box('#study'), body: box('.phone-body'), screen: box('#study .viewport')};
      });
      const at = 'at ' + width + ' ';
      const scale = screen.height / SCREEN.height;
      if (scale > 1.001 || scale < .5) wrong(at + 'its scale is ' + scale.toFixed(3));
      if (!near(screen.width / screen.height, SCREEN.width / SCREEN.height, .002)) wrong(at + 'the screen has other proportions');
      if (!near(body.left + body.width / 2, place.left + place.width / 2, 1.5)) wrong(at + 'it is not in the middle');
      if (body.top < place.top || body.top + body.height > place.top + place.height + .5) wrong(at + 'it is cut');
      const size = await app(page).locator('body').evaluate(() => [innerWidth, innerHeight]);
      if (String(size) !== String([SCREEN.width, SCREEN.height])) wrong(at + 'the app is ' + size.join(' by '));
      const first = Math.min(...(await controls(page)).map(box => box.top));
      if (first < 62) wrong(at + 'a control starts ' + first + ' from the top, under the status bar');
    }
  },

  keyboard: async (open, wrong) => {
    const page = await open(1440, 'width=390&page=chat&a11y=1');
    await ready(page);
    const field = app(page).locator('textarea, input').last();
    const key = name => page.locator('.phone-keys button[data-key="' + name + '"]');
    const press = async (...names) => {
      for (const name of names) await key(name).click();
    };
    const inApp = async () => (await controls(page)).filter(box => box.field).at(-1);
    // What a key does reaches the field a frame or two later.
    const says = async words => {
      for (let i = 0; i < 20 && await field.inputValue() !== words; i++) await page.waitForTimeout(100);
      return await field.inputValue() === words;
    };

    // The home bar's own top edge.
    if ((await inApp()).bottom > SCREEN.height - 13) wrong('the field at rest reaches the home bar');
    const box = await field.boundingBox();
    await page.mouse.click(box.x + box.width / 3, box.y + box.height / 2);
    if (!await settled(page, true)) wrong('a press on the field does not bring it up');
    const high = await inApp();
    if (high.bottom > KEYS_TOP) wrong('the field ends at ' + high.bottom + ', under it');

    // The first letter is a capital by itself, or with shift.
    if (await key('H').count() === 0) await press('shift');
    await press('H', 'i', 'space', 'o', 'k');
    if (!await says('Hi ok')) wrong('"Hi ok" came out as "' + await field.inputValue() + '"');
    await press('delete');
    await says('Hi o');
    await page.keyboard.type('!');
    if (!await says('Hi o!')) wrong('delete and the computer\'s own keys gave "' + await field.inputValue() + '"');
    if (await page.evaluate(() => document.activeElement.tagName) !== 'IFRAME') wrong('a key took the focus from the field');

    const toggle = page.locator('[data-toggle="keyboard"]');
    await toggle.click();
    if (!await settled(page, false)) wrong('switched off, it stays');
    if (new URL(page.url()).searchParams.get('keyboard') !== '0') wrong('off is not in the address');
    await toggle.click();
    if (!await settled(page, true)) wrong('switched on, it does not come for the field that has the focus');

    await page.click('[data-set="lang"] [data-value="es"]');
    await key('ñ').waitFor();
    if (!await settled(page, true)) wrong('another language takes it down');

    await page.click('[data-set="width"] [data-value="820"]');
    await page.waitForTimeout(300);
    if (await page.locator('.phone-body').isVisible()) wrong('a tablet is drawn as a phone');
    if (await page.locator('#phone-keyboard').isVisible()) wrong('the Keyboard switch stays on a tablet');
  },

  search: async (open, wrong) => {
    // The search on Tasks: return is the field's own, and takes the keyboard down.
    const page = await open(1440, 'width=390&page=tasks&a11y=1');
    await ready(page);
    // Once it has the focus, a form for the browser's own suggestions stands before it.
    const field = app(page).locator('flt-semantics :is(input, textarea)').first();
    const box = await field.boundingBox();
    await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
    if (!await settled(page, true)) wrong('the keyboard does not come up');
    for (const name of 'map') await page.locator('.phone-keys button').getByText(name, {exact: true}).or(page.locator('.phone-keys button').getByText(name.toUpperCase(), {exact: true})).click();
    await page.locator('.phone-keys button[data-key="return"]').click();
    if (!await settled(page, false)) wrong('return leaves the keyboard up');
    if ((await field.inputValue()).toLowerCase() !== 'map') wrong('the word is not in the field');
    if (!await page.locator('.phone-keys').evaluate(keys => keys.inert)) wrong('the keys can be reached while they are down');
  },

  island: async (open, wrong) => {
    const page = await open(1440, 'width=390&page=tasks&a11y=1', {look: 'hyper'});
    await ready(page);
    const signal = async seen => page.waitForFunction(seen => getComputedStyle(document.querySelector('.phone-signal')).opacity === seen,
      seen ? '1' : '0').then(() => true, () => false);
    if (!await signal(false)) wrong('the signal stands under HyperOS\'s grown island');
    await app(page).locator('flt-semantics[role="tab"]').first().click();
    if (!await signal(true)) wrong('on Today the signal doesn\'t come back');
  },

  narrow: async (open, wrong) => {
    const page = await open(640, 'page=chat&a11y=1');
    await ready(page);
    const press = async () => {
      const box = await app(page).locator('textarea, input').last().boundingBox();
      await page.mouse.click(box.x + box.width / 3, box.y + box.height / 2);
    };
    await press();
    if (!await settled(page, true)) wrong('a press on the field does not bring the keyboard up');
    const toggle = page.locator('[data-toggle="keyboard"]');
    if (await toggle.isVisible()) wrong('the switch is outside the drawer');
    await page.click('#customise');
    await page.waitForTimeout(350);
    const [device, row] = await Promise.all([page.locator('[data-set="width"]').boundingBox(), toggle.boundingBox()]);
    if (!row || row.y < device.y + device.height || row.y > device.y + device.height + 12) wrong('the switch is not under Device');
    await toggle.click();
    await page.keyboard.press('Escape');
    await settled(page, false);
    await press();
    await page.waitForTimeout(600);
    if (await page.evaluate(() => window.keyboardAt)) wrong('switched off, it comes');
  },

  edge: async (open, wrong) => {
    const page = await open(520, 'page=tasks&a11y=1');
    await ready(page);
    await page.evaluate(() => { document.querySelector('#study iframe').contentWindow.sameApp = true; });
    const at = async width => {
      await page.setViewportSize({width, height: 900});
      await page.waitForTimeout(300);
      const {y, height} = await page.locator('#study .stage').boundingBox();
      return [await page.locator('.phone-body').isVisible(), y, height];
    };
    const [there, gone, back] = [await at(462), await at(461), await at(462)];
    if (!there[0] || gone[0] || !back[0]) wrong('it does not come and go at its own width');
    if (String(there.slice(1)) !== String(gone.slice(1))) wrong('its place is ' + there.slice(1) + ' with it and ' + gone.slice(1) + ' without');
    if (!await page.evaluate(() => document.querySelector('#study iframe').contentWindow.sameApp)) wrong('the app starts again');
  },

  elsewhere: async (open, wrong) => {
    for (const [name, width, options] of [
      ['a window with no room beside it', 402, {}], ['a low window', 1280, {height: 560}],
      ['a phone', 402, {touch: true}], ['an unfolded phone', 640, {touch: true}],
      ['a phone on its side', 844, {height: 390, touch: true}], ['a component\'s page', 1440, {path: 'button/'}],
    ]) {
      const page = await open(width, 'width=390', options);
      await page.locator('iframe').first().waitFor();
      await page.waitForTimeout(500);
      if (await page.locator('.phone-body').isVisible()) wrong(name + ' has the phone');
      if (options.path) continue;
      const links = await page.evaluate(() => [...document.querySelectorAll('a')].filter(a => /examples/.test(a.href)).map(a => a.href));
      if (links.some(href => /[?&](phone|keyboard|device)=/.test(href))) wrong('the full app opens with the phone\'s settings');
    }
    // A tablet has the phone, and its own keyboard.
    const page = await open(820, 'width=390&page=chat&a11y=1', {height: 1180, touch: true});
    await ready(page);
    await app(page).locator('textarea, input').last().tap();
    await page.waitForTimeout(800);
    if (await page.evaluate(() => window.keyboardAt)) wrong('the drawn keyboard comes under a finger');
    await page.click('#customise');
    if (await page.locator('#phone-keyboard').isVisible()) wrong('its switch is there without a mouse');
  },
};

// Checks the phone on the site at [base] and hands what is wrong with each part to [told].
export async function checkPhone(browser, base, told) {
  for (const [name, part] of Object.entries(parts)) {
    const problems = [];
    const contexts = [];
    const open = async (width, query, {height = 900, touch = false, path = 'stint/', look = LOOK} = {}) => {
      const context = await browser.newContext({viewport: {width, height}, hasTouch: touch, isMobile: touch});
      contexts.push(context);
      const page = await context.newPage();
      page.setDefaultTimeout(20000);
      await page.addInitScript(() => {
        window.keyboardAt = 0;
        addEventListener('stint-phone', event => {
          if ('rise' in event.detail) window.keyboardAt = event.detail.rise;
        });
      });
      await page.goto(base + path + '?look=' + look + '&' + query);
      return page;
    };
    try {
      await part(open, problem => problems.push(problem));
    } catch (error) {
      problems.push('the check broke: ' + error.message.split('\n')[0]);
    }
    for (const context of contexts) await context.close();
    told(name, problems);
  }
}
