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

// A look's Stint with a [query]: the page to open, the theme. On the [phone] the site draws, it is told so.
export function addressOf(id, query, args, {phone = false} = {}) {
  const own = args.address?.replace('{look}', id);
  const url = new URL(own ?? (looks[id].wasm ? 'examples-wasm/' : 'examples/'), args.base);
  url.search = new URLSearchParams({
    stint: id, ...Object.fromEntries(new URLSearchParams(query)), ...(phone ? {device: 'phone', phone: '1', keyboard: 'none'} : {}),
  });
  return url.href;
}

// Whether anything stands on the page: one pixel in fifty is of another colour than the first. One-bit has two in all.
const drawnOn = seen => seen.filter((value, at) => value !== seen[at % 3]).length > seen.length / 50;

// How far two pictures are from each other: the mean of their colours' distances.
export const apart = (one, other) => one.reduce((sum, value, at) => sum + Math.abs(value - other[at]), 0) / one.length;

// The phone the site draws: its screen, and its body round that (assets/phone.svg).
export const phone = {screen: {width: 402, height: 874}, body: {width: 438, height: 910}};
const signs = ['phone.js', 'phone.css'].map(name => fs.readFileSync(new URL(name, import.meta.url), 'utf8'));
const body = 'data:image/svg+xml;base64,' + fs.readFileSync(new URL('assets/phone.svg', site), 'base64');

export async function camera({reducedMotion = 'reduce'} = {}) {
  const browser = await chromium.launch({channel: 'chromium', args: ['--enable-gpu', '--use-angle=default']});
  const desk = await browser.newContext(), idle = [];

  // [shot] drawn [width] × [height] large as WebP, and its colours on a coarse grid, to compare two by. A [quality] of 1
  // keeps every pixel. [inPhone], the shot is the screen of the drawn phone, on a clear ground. Each picture at a time has
  // a canvas of its own; on one they would wait for each other.
  const drawn = async (shot, options) => {
    const canvas = idle.pop() ?? await desk.newPage();
    try {
      return await drawnOnto(canvas, shot, options);
    } finally {
      idle.push(canvas);
    }
  };
  const drawnOnto = async (canvas, shot, {width, height, quality = .8, type = 'png', inPhone = false}) => {
    const {webp, seen} = await canvas.evaluate(async ([shot, width, height, quality, type, body]) => {
      const load = async source => {
        const image = Object.assign(new Image(), {src: source});
        await image.decode();
        return image;
      };
      const image = await load('data:image/' + type + ';base64,' + shot);
      const sheet = Object.assign(document.createElement('canvas'), {width, height});
      const draw = sheet.getContext('2d', {willReadFrequently: true});
      draw.imageSmoothingQuality = 'high';
      if (body) {
        // As in phone.css: the body's border draws the screen's corners, over a screen cut a little inside them.
        const point = width / 438;
        const screen = [18, 18, 402, 874].map(n => n * point);
        draw.save();
        draw.beginPath();
        draw.roundRect(...screen, 56 * point);
        draw.clip();
        draw.drawImage(image, ...screen);
        draw.restore();
        draw.drawImage(await load(body), 0, 0, width, height);
      } else {
        draw.drawImage(image, 0, 0, width, height);
      }
      const {data} = draw.getImageData(0, 0, width, height);
      // One string of bytes: a list of so many numbers takes a second to hand over. A clear pixel counts as black: what
      // colour it has besides is chance.
      let seen = '';
      for (let at = 0; at < data.length; at += 4 * 7) {
        const solid = data[at + 3] / 255;
        seen += String.fromCharCode(data[at] * solid, data[at + 1] * solid, data[at + 2] * solid);
      }
      return {webp: sheet.toDataURL('image/webp', quality).split(',')[1], seen: btoa(seen)};
    }, [shot, width, height, quality, type, inPhone && body]);
    return {webp, seen: Buffer.from(seen, 'base64')};
  };

  // The page at [url] in a window [width] × [height] large, at two pixels a point, once it is drawn and stands still:
  // its fonts are in and its parts have arrived. The timer's figures go on, unless it is [held]: then the app's clocks
  // stand from the start, and every picture says the same time. The page is scrolled by [scroll] first, up where that is
  // under 0; then the buttons named by [press] are pressed, one after another; then a finger comes to rest on the one
  // named by [touch], which answers it in full.
  // With [night] true or false the app is on the drawn phone, whose signs stand over it in the ink the app asks for.
  async function still(url, {width, height, press = [], scroll = 0, touch, night, darkFoot = false, held = false}) {
    const context = await browser.newContext({
      viewport: {width, height}, deviceScaleFactor: 2, hasTouch: Boolean(touch), reducedMotion: touch ? 'no-preference' : reducedMotion,
    });
    try {
      const page = await context.newPage();
      await page.addInitScript(held => {
        window.phoneNews = [];
        addEventListener('stint-phone', event => window.phoneNews.push(event.detail));
        // Dart's periodic timers.
        if (held) window.setInterval = () => 0;
      }, held);
      await page.goto(url);
      await page.locator('flutter-view').waitFor({state: 'attached', timeout: 60000});
      if (night !== undefined) {
        await page.addScriptTag({content: signs[0]});
        await page.addStyleTag({content: signs[1] + '.phone-bars { display: block; position: fixed; z-index: 1; }'});
        await page.evaluate(([night, darkFoot]) => {
          const drawn = phoneSigns(document.body);
          drawn.night = night;
          drawn.darkFoot = darkFoot;
          for (const news of window.phoneNews) drawn.hear(news);
          addEventListener('stint-phone', event => drawn.hear(event.detail));
        }, [night, darkFoot]);
      }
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
          // Under a finger the page has its motion, and a light that moves by itself doesn't come to rest.
          if (touch && i === 12) return picture;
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
      if (scroll) {
        await page.mouse.move(width * .6, height / 2);
        await page.mouse.wheel(0, scroll);
        await page.mouse.move(0, 0);
        picture = await rest();
      }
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

  return {still, drawn, close: () => browser.close()};
}
