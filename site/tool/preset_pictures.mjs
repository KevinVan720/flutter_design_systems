// The pictures of the Presets pages, assets/presets/<look>-<style>-<day or night>.webp: a phone's whole screen in every
// style of every look, with the signs of the phone the site draws (phone.js), whose body the pages lay round them. Take
// them again after a look, a preset or Stint changed, from the served build:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium
//   python3 site/tool/serve.py &
//   node site/tool/preset_pictures.mjs [--base URL] [--looks a,b] [--jobs 4]
//
// Each is Stint's Today page on that phone, or what looks.json opens for a look whose styles Today doesn't tell
// apart ("presetView"), with a finger resting on a control where they differ under one ("presetTouch"). A look that
// shows its styles side by side on its own page ("stylesCaption") gets them twice as large too, in assets/styles/. It
// tells which pictures hardly differ from their look's default: such a style needs another view, or a place in
// "stylesAlike", which leaves it off the Presets page.
import fs from 'node:fs';
import {parseArgs} from 'node:util';
import {addressOf, apart, camera, chosen, looks, options, phone, site} from './pictures.mjs';

const {values: args} = parseArgs({options: {...options, jobs: {type: 'string', default: '4'}}});

const {width, height} = phone.screen;
const folder = new URL('assets/presets/', site), large = new URL('assets/styles/', site);
for (const each of [folder, large]) fs.mkdirSync(each, {recursive: true});

const {still, drawn, close} = await camera();

const jobs = [];
for (const [id, look] of chosen(args)) {
  for (const style of Object.keys(look.styles)) {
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
    const view = Object.fromEntries(new URLSearchParams(look.presetView ?? 'page=today'));
    const url = addressOf(id, new URLSearchParams({preset: style, ...view, theme}), args, {phone: true});
    const night = theme === 'night' || Boolean(look.stylesDark?.includes(style));
    const darkFoot = Boolean(look.stylesDarkFoot?.includes(style));
    const picture = await still(url, {width, height, touch: look.presetTouch, night, darkFoot, held: true});
    const keep = (folder, {webp}) => {
      const file = new URL(id + '-' + style + '-' + theme + '.webp', folder);
      fs.writeFileSync(file, Buffer.from(webp, 'base64'));
      bytes += fs.statSync(file).size;
    };
    keep(folder, picture);
    if (look.stylesCaption) keep(large, await drawn(picture.shot, {width: width * 2, height: height * 2}));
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
