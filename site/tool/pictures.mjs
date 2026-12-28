// What the scripts that take pictures of Stint share (stint_pictures.mjs, preset_pictures.mjs, package_pictures.mjs): a
// look's address in a served build, a page once it stands still, and a WebP of it. They drive a full Chrome without a
// window: the headless shell draws in software, too slowly for Liquid Glass.
import fs from 'node:fs';
import {chromium} from 'playwright-core';

export const site = new URL('../', import.meta.url);
export const looks = JSON.parse(fs.readFileSync(new URL('looks.json', site)));

// The options every one of them takes.
export const options = {
  base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
  // Where a look's Stint is served on its own, without the site: an address with {look} for its name in looks.json.
  address: {type: 'string'},
  looks: {type: 'string'},
};

// The looks of --looks, or all of this repository.
export const chosen = args => Object.entries(looks).filter(([id, look]) =>
  args.looks ? args.looks.split(',').includes(id) : !look.reference);

// A look's Stint with a [query]: the page to open, the theme.
export function addressOf(id, query, args) {
  const own = args.address?.replace('{look}', id);
  const url = new URL(own ?? (looks[id].wasm ? 'examples-wasm/' : 'examples/'), args.base);
  url.search = new URLSearchParams({stint: id, ...Object.fromEntries(new URLSearchParams(query))});
  return url.href;
}

// Whether anything stands on the page: one pixel in fifty is of another colour than the first. One-bit has two in all.
const drawnOn = seen => seen.filter((value, at) => value !== seen[at % 3]).length > seen.length / 50;

// How far two pictures are from each other: the mean of their colours' distances.
export const apart = (one, other) => one.reduce((sum, value, at) => sum + Math.abs(value - other[at]), 0) / one.length;

export async function camera({reducedMotion = 'reduce'} = {}) {
  const browser = await chromium.launch({channel: 'chromium', args: ['--enable-gpu', '--use-angle=default']});
  const canvas = await (await browser.newContext()).newPage();

  // [shot] drawn [width] × [height] large as WebP, and its colours on a coarse grid, to compare two by. A [quality] of 1
  // keeps every pixel.
  const drawn = (shot, {width, height, quality = .8, type = 'png'}) => canvas.evaluate(
    async ([shot, width, height, quality, type]) => {
      const image = new Image();
      image.src = 'data:image/' + type + ';base64,' + shot;
      await image.decode();
      const sheet = Object.assign(document.createElement('canvas'), {width, height});
      const draw = sheet.getContext('2d', {willReadFrequently: true});
      draw.imageSmoothingQuality = 'high';
      draw.drawImage(image, 0, 0, width, height);
      const {data} = draw.getImageData(0, 0, width, height);
      const seen = [];
      for (let at = 0; at < data.length; at += 4 * 7) seen.push(data[at], data[at + 1], data[at + 2]);
      return {webp: sheet.toDataURL('image/webp', quality).split(',')[1], seen};
    }, [shot, width, height, quality, type]);

  // The page at [url] in a window [width] × [height] large, at two pixels a point, once it is drawn and stands still:
  // its fonts are in and its parts have arrived. The timer's figures go on. The buttons named by [press] are pressed
  // first, one after another; then a finger comes to rest on the one named by [touch], which answers it in full.
  async function still(url, {width, height, press = [], touch}) {
    const context = await browser.newContext({
      viewport: {width, height}, deviceScaleFactor: 2, hasTouch: Boolean(touch), reducedMotion: touch ? 'no-preference' : reducedMotion,
    });
    try {
      const page = await context.newPage();
      await page.goto(url);
      await page.locator('flutter-view').waitFor({state: 'attached', timeout: 60000});
      await page.waitForTimeout(2000);
      const look = async () => {
        const shot = (await page.screenshot()).toString('base64');
        return {shot, ...await drawn(shot, {width, height})};
      };
      const rest = async () => {
        let picture = await look();
        for (let i = 0; ; i++) {
          await page.waitForTimeout(700);
          const next = await look();
          const same = apart(picture.seen, next.seen) < .5 && drawnOn(next.seen);
          picture = next;
          if (same) return picture;
          if (i === 40) throw new Error(url + ' never stands still');
        }
      };
      // The middle of the button called [name].
      const middleOf = async name => {
        await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
        const button = page.locator('flt-semantics[role="button"], flt-semantics[role="tab"]')
          .filter({hasText: name}).or(page.locator('[aria-label^="' + name + '"]')).first();
        await button.waitFor({state: 'attached', timeout: 10000});
        const box = await button.boundingBox();
        return {x: box.x + box.width / 2, y: box.y + box.height / 2};
      };
      let picture = await rest();
      for (const name of press) {
        const {x, y} = await middleOf(name);
        await page.mouse.click(x, y);
        await page.mouse.move(0, 0);
        picture = await rest();
      }
      if (touch) {
        const finger = await middleOf(touch);
        await (await context.newCDPSession(page)).send('Input.dispatchTouchEvent', {type: 'touchStart', touchPoints: [finger]});
        await page.waitForTimeout(600);
        picture = await rest();
      }
      return picture;
    } finally {
      await context.close();
    }
  }

  return {still, drawn, canvas, close: () => browser.close()};
}
