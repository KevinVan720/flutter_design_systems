// The pictures of the Presets pages, assets/presets/<look>-<style>-<day or night>.webp: a phone's whole screen in every
// style of every look. Take them again after a look, a preset or Stint changed, from the served build:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium
//   python3 site/tool/serve.py &
//   node site/tool/preset_pictures.mjs [--base URL] [--looks a,b] [--jobs 4]
//
// Each is Stint's Today page in a 402 × 874 window, or the page looks.json names for a look whose styles Today doesn't
// tell apart ("presetPage"); Liquid Glass's are cut from its picture of them side by side ("stylesPicture"). It tells
// which pictures hardly differ from their look's default: such a style needs another page, or a place in "stylesAlike",
// which leaves it off the Presets page.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {addressOf, apart, camera, chosen, looks, options, site} from './pictures.mjs';

const {values: args} = parseArgs({options: {...options, jobs: {type: 'string', default: '4'}}});

const [width, height] = [402, 874];
const folder = new URL('assets/presets/', site);
fs.mkdirSync(folder, {recursive: true});

const {still, canvas, close} = await camera();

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
for (const [id, look] of chosen(args)) {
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
    const url = addressOf(id, new URLSearchParams({preset: style, page: look.presetPage || 'today', theme}), args);
    const picture = await still(url, {width, height});
    const file = new URL(id + '-' + style + '-' + theme + '.webp', folder);
    fs.writeFileSync(file, Buffer.from(picture.webp, 'base64'));
    bytes += fs.statSync(file).size;
    seen.set([id, style, theme].join('/'), picture.seen);
  }
}
await Promise.all(Array.from({length: Number(args.jobs)}, work));
await close();

for (const [name, colours] of seen) {
  const [id, style, theme] = name.split('/');
  const first = Object.keys(looks[id].styles)[0];
  const own = seen.get([id, first, theme].join('/'));
  if (style === first || !own) continue;
  const far = apart(colours, own);
  if (far < 3) console.log(name + ' is hardly told from the default: ' + far.toFixed(1));
}
console.log(seen.size + ' pictures, ' + Math.round(bytes / 1024) + ' KB');
