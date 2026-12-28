// Takes the pictures on each package's page, in its README and on pub.dev: packages/<package>/screenshots/, Stint in light
// and in dark mode, on a desktop and on a phone. package_pictures.json says which page each shows and what one sees on it;
// the words go into the README and the pubspec. Run it on a build whose Stint has changed:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium
//   python3 site/tool/serve.py &
//   node site/tool/package_pictures.mjs [--base URL] [--looks a,b] [--jobs 2] [--out folder] [--words]
//
// With --out the pictures go into that folder, one for each look, and no package changes: to look at them first. With
// --words only the words change.
import fs from 'node:fs';
import path from 'node:path';
import {parseArgs} from 'node:util';
import {addressOf, camera, looks, options, site} from './pictures.mjs';

const {values: args} = parseArgs({
  options: {
    ...options,
    jobs: {type: 'string', default: '2'},
    out: {type: 'string'},
    words: {type: 'boolean'},
  },
});

const all = JSON.parse(fs.readFileSync(new URL('package_pictures.json', import.meta.url)));
const packages = new URL('../packages/', site);

// How large the window is, by how a picture's name begins, and how large the picture. The pages of Stint in a row under
// each other in some READMEs are small.
const frames = [
  [/^stint\//, {width: 375, height: 812}, {width: 288, height: 624}],
  [/^(desktop|tablet)_/, {width: 1024, height: 768}, {width: 2048, height: 1536}],
  [/^/, {width: 375, height: 812}, {width: 750, height: 1624}],
];

// pub.dev's limit for the words under a picture, which this repository keeps for a README's too.
const longest = 160;
// Every pixel as it is up to this size, which looks in flat colours keep to; above it as good as fits.
const [whole, most] = [150e3, 600e3];

const jobs = [], faults = [];
for (const [id, pictures] of Object.entries(all)) {
  if (args.looks && !args.looks.split(',').includes(id)) continue;
  if (!looks[id]) faults.push(`${id} is no look of looks.json`);
  for (const [name, picture] of Object.entries(pictures)) {
    const mode = name.match(/_(light|dark)$/)?.[1];
    if (!mode) faults.push(`${id}/${name} ends in neither _light nor _dark`);
    if (picture.says.length > longest) faults.push(`${id}/${name} says ${picture.says.length} characters, over ${longest}`);
    if (/["\\<>]/.test(picture.says)) faults.push(`${id}/${name} has a sign in its words that a README or a pubspec would misread`);
    jobs.push({id, name, mode, ...picture});
  }
}
if (faults.length) throw new Error(faults.join('\n'));

const folderOf = id => args.out
  ? path.join(args.out, id)
  : new URL(`${looks[id].package}/screenshots/`, packages).pathname.replaceAll('%20', ' ');

if (!args.words) {
  const {still, drawn, close} = await camera();
  const waiting = [...jobs];
  async function work() {
    for (let job; (job = waiting.shift());) {
      const {id, name, mode, page, press} = job;
      const [, frame, size] = frames.find(([begins]) => begins.test(name));
      const {shot} = await still(addressOf(id, `page=${page}&theme=${mode}`, args), {...frame, press});
      let picture;
      for (const quality of [1, .92, .86, .8, .72]) {
        picture = Buffer.from((await drawn(shot, {...size, quality})).webp, 'base64');
        if (picture.length <= (quality === 1 ? whole : most)) break;
      }
      const file = path.join(folderOf(id), name + '.webp');
      fs.mkdirSync(path.dirname(file), {recursive: true});
      fs.writeFileSync(file, picture);
      console.log(`${id}/${name}: ${Math.round(picture.length / 1024)} KB`);
    }
  }
  await Promise.all(Array.from({length: Number(args.jobs)}, work));
  await close();
}

// The words: a README's alt texts, and the descriptions of a pubspec's screenshots.
if (!args.out) {
  for (const id of new Set(jobs.map(job => job.id))) {
    const folder = new URL(looks[id].package + '/', packages);
    const readme = new URL('README.md', folder), pubspec = new URL('pubspec.yaml', folder);
    let page = fs.readFileSync(readme, 'utf8'), spec = fs.readFileSync(pubspec, 'utf8');
    for (const {name, says} of jobs.filter(job => job.id === id)) {
      const image = new RegExp(`(<img src="[^"]*/screenshots/${name}\\.webp"[^>]* alt=")[^"]*"`);
      if (!image.test(page)) throw new Error(`${looks[id].package}/README.md shows no ${name}.webp`);
      page = page.replace(image, (_, before) => `${before}${says}"`);
      const listed = new RegExp(`(- description: ).*(\\n +path: screenshots/${name}\\.webp)`);
      if (listed.test(spec)) spec = spec.replace(listed, (_, before, after) => `${before}"${says}"${after}`);
      else if (!name.includes('/')) throw new Error(`${looks[id].package}/pubspec.yaml lists no ${name}.webp`);
    }
    fs.writeFileSync(readme, page);
    fs.writeFileSync(pubspec, spec);
  }
}
console.log(`${jobs.length} pictures of ${new Set(jobs.map(job => job.id)).size} looks`);
