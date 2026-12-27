// The pictures of the Presets pages, assets/presets/<look>-<style>-<day or night>.webp: a phone's whole screen in every
// style of every look. Take them again after a look, a preset or Stint changed, from the served build:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium
//   python3 site/tool/serve.py &
//   node site/tool/preset_pictures.mjs [--base URL] [--looks a,b] [--jobs 4]
//
// Each is Stint's Today page in a 402 × 874 window, or the page looks.json names for a look whose styles Today doesn't
// tell apart ("presetPage"); Liquid Glass's are cut from its picture of them side by side ("stylesPicture"). It tells which pictures hardly differ from their look's default: such a style needs
// another page, or a place in "stylesAlike", which leaves it off the Presets page. It drives a full Chrome without a
// window: the headless shell draws in software, too slowly for Liquid Glass.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {chromium} from 'playwright-core';

const {values: args} = parseArgs({
  options: {
    base: {type: 'string', default: 'http://127.0.0.1:8000/docs/'},
    looks: {type: 'string'},
    jobs: {type: 'string', default: '4'},
  },
});

const site = new URL('../', import.meta.url);
const all = JSON.parse(fs.readFileSync(new URL('looks.json', site)));
const looks = Object.entries(all).filter(([id, look]) =>
  args.looks ? args.looks.split(',').includes(id) : !look.reference);
const [width, height] = [402, 874];
const folder = new URL('assets/presets/', site);
fs.mkdirSync(folder, {recursive: true});

const browser = await chromium.launch({channel: 'chromium', args: ['--enable-gpu', '--use-angle=default']});
const context = await browser.newContext({viewport: {width, height}, deviceScaleFactor: 2, reducedMotion: 'reduce'});
const canvas = await context.newPage();

// The picture at its own size as WebP, and its colours on a coarse grid, to compare two by.
const drawn = shot => canvas.evaluate(async ([shot, width, height]) => {
  const image = new Image();
  image.src = 'data:image/png;base64,' + shot;
  await image.decode();
  const sheet = Object.assign(document.createElement('canvas'), {width, height});
  const draw = sheet.getContext('2d', {willReadFrequently: true});
  draw.imageSmoothingQuality = 'high';
  draw.drawImage(image, 0, 0, width, height);
  const {data} = draw.getImageData(0, 0, width, height);
  const seen = [];
  for (let at = 0; at < data.length; at += 4 * 7) seen.push(data[at], data[at + 1], data[at + 2]);
  return {webp: sheet.toDataURL('image/webp', .8).split(',')[1], seen};
}, [shot, width, height]);

// Whether anything stands on the page: one pixel in fifty is of another colour than the first. One-bit has two in all.
const drawnOn = seen => seen.filter((value, at) => value !== seen[at % 3]).length > seen.length / 50;

// How far two pictures are from each other: the mean of their colours' distances.
const apart = (one, other) => one.reduce((sum, value, at) => sum + Math.abs(value - other[at]), 0) / one.length;

// A part of a WebP picture as one of its own: its left, top, width and height.
const cut = (picture, box) => canvas.evaluate(async ([picture, [x, y, width, height]]) => {
  const image = new Image();
  image.src = 'data:image/webp;base64,' + picture;
  await image.decode();
  const sheet = Object.assign(document.createElement('canvas'), {width, height});
  sheet.getContext('2d').drawImage(image, x, y, width, height, 0, 0, width, height);
  return sheet.toDataURL('image/webp', .85).split(',')[1];
}, [picture, box]);

const jobs = [];
for (const [id, look] of looks) {
  // A look whose styles tell apart only over a picture is cut from its picture of them side by side.
  const cards = look.stylesPicture?.cards;
  for (const [at, style] of Object.keys(look.styles).entries()) {
    if (cards) {
      for (const theme of ['day', 'night']) {
        const whole = fs.readFileSync(new URL('assets/' + look.stylesPicture[theme], site)).toString('base64');
        fs.writeFileSync(new URL(id + '-' + style + '-' + theme + '.webp', folder), Buffer.from(await cut(whole, cards[at]), 'base64'));
      }
      continue;
    }
    if (look.stylesAlike?.includes(style)) continue;
    const only = look.stylePairs?.[style]?.[0];
    for (const theme of only ? [only] : ['day', 'night']) jobs.push({id, look, style, theme});
  }
}
const seen = new Map();
let bytes = 0;
async function work() {
  for (let job; (job = jobs.shift());) {
    const {id, look, style, theme} = job;
    const url = new URL((look.wasm ? 'examples-wasm' : 'examples') + '/', args.base);
    url.search = new URLSearchParams({stint: id, preset: style, page: look.presetPage || 'today', theme});
    const page = await context.newPage();
    await page.goto(url.href);
    await page.locator('flutter-view').waitFor({state: 'attached', timeout: 60000});
    // Until it is drawn and stands still: its fonts are in and its parts have arrived. The timer's figures go on.
    const shot = async () => drawn((await page.screenshot()).toString('base64'));
    await page.waitForTimeout(2000);
    let picture = await shot();
    for (let i = 0; ; i++) {
      await page.waitForTimeout(700);
      const next = await shot();
      const still = apart(picture.seen, next.seen) < .5 && drawnOn(next.seen);
      picture = next;
      if (still) break;
      if (i === 40) throw new Error([id, style, theme].join('/') + ' never stands still');
    }
    await page.close();
    const file = new URL(id + '-' + style + '-' + theme + '.webp', folder);
    fs.writeFileSync(file, Buffer.from(picture.webp, 'base64'));
    bytes += fs.statSync(file).size;
    seen.set([id, style, theme].join('/'), picture.seen);
  }
}
await Promise.all(Array.from({length: Number(args.jobs)}, work));
await browser.close();

for (const [name, colours] of seen) {
  const [id, style, theme] = name.split('/');
  const first = Object.keys(all[id].styles)[0];
  const own = seen.get([id, first, theme].join('/'));
  if (style === first || !own) continue;
  const far = apart(colours, own);
  if (far < 3) console.log(name + ' is hardly told from the default: ' + far.toFixed(1));
}
console.log(seen.size + ' pictures, ' + Math.round(bytes / 1024) + ' KB');
