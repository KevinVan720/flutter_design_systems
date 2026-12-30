// Takes the pictures on each package's page, in its README and on pub.dev: packages/<package>/screenshots/, Stint in light
// and in dark mode, on a desktop and on a phone, the one the site draws. package_pictures.json says which page each large
// one shows, how far it is scrolled so that nothing is cut in half under a header, and what one sees on it; the words go
// into the README and the pubspec. Under them every README has the same row of small phones, a page of Stint each (PAGES),
// which the package itself leaves out (.pubignore). Run it on a build whose Stint has changed:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install chromium
//   python3 site/tool/serve.py &
//   node site/tool/package_pictures.mjs [--base URL] [--looks a,b] [--jobs 2] [--out folder] [--large] [--words]
//
// With --out the pictures go into that folder, one for each look, and no package changes: to look at them first. With
// --large the small phones are left as they are, and with --words only the words change. The timer stands, and a picture
// on which nothing has changed keeps its file.
import fs from 'node:fs';
import path from 'node:path';
import {parseArgs} from 'node:util';
import {addressOf, camera, looks, options, phone, site} from './pictures.mjs';

const {values: args} = parseArgs({
  options: {
    ...options,
    jobs: {type: 'string', default: '2'},
    out: {type: 'string'},
    large: {type: 'boolean'},
    words: {type: 'boolean'},
  },
});

const all = JSON.parse(fs.readFileSync(new URL('package_pictures.json', import.meta.url)));
const packages = new URL('../packages/', site);

// The pages of Stint in the row of small phones, in light mode and under it in dark mode: 96 px wide in the README.
const PAGES = {today: 'Today', tasks: 'Tasks', detail: 'A task', projects: 'Projects', time: 'Time', chats: 'Chats'};
const MODES = ['light', 'dark'];
const small = Object.fromEntries(MODES.flatMap(mode => Object.entries(PAGES).map(([page, title]) =>
  [`stint/${page}_${mode}`, {page, says: `${title}, ${mode} mode`}])));

// How large the window is, by how a picture's name begins, and how large the picture: a phone's with its body, on a
// clear ground. A picture keeps every pixel up to [whole] bytes, which looks in flat colours keep to; above it it is as
// good as fits into [most].
const inPhone = height => ({width: Math.round(height * phone.body.width / phone.body.height), height, inPhone: true});
const large = {whole: 150e3, most: 600e3};
const frames = [
  [/^(desktop|tablet)_/, {width: 1024, height: 768}, {width: 2048, height: 1536}, large],
  [/^stint\//, phone.screen, inPhone(598), {whole: 0, most: 20e3}],
  [/^/, phone.screen, inPhone(2 * phone.body.height), large],
];

// pub.dev's limit for the words under a picture, which this repository keeps for a README's too.
const longest = 160;

const jobs = [], faults = [];
for (const [id, pictures] of Object.entries(all)) {
  if (args.looks && !args.looks.split(',').includes(id)) continue;
  if (!looks[id]) faults.push(`${id} is no look of looks.json`);
  for (const [name, picture] of Object.entries({...pictures, ...small})) {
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
  // Whether two pictures show the same. The graphics card draws an edge a little differently each time, by up to 46 of 255.
  const alike = async (before, now, size) => {
    const [one, other] = await Promise.all([before, now].map(picture =>
      drawn(picture.toString('base64'), {...size, inPhone: false, type: 'webp'})));
    return one.seen.every((value, at) => Math.abs(value - other.seen[at]) < 64);
  };
  const waiting = jobs.filter(({name}) => !(args.large && name in small));
  async function work() {
    for (let job; (job = waiting.shift());) {
      const {id, name, mode, page, press, scroll} = job;
      const [, frame, size, {whole, most}] = frames.find(([begins]) => begins.test(name));
      const onPhone = frame === phone.screen;
      const address = addressOf(id, `page=${page}&theme=${mode}`, args, {phone: onPhone});
      const {shot} = await still(address, {...frame, press, scroll, night: onPhone ? mode === 'dark' : undefined, held: true});
      let picture;
      for (const quality of [1, .92, .86, .8, .72, .64, .56, .48, .4, .32].slice(whole ? 0 : 1)) {
        picture = Buffer.from((await drawn(shot, {...size, quality})).webp, 'base64');
        if (picture.length <= (quality === 1 ? whole : most)) break;
      }
      const file = path.join(folderOf(id), name + '.webp');
      if (fs.existsSync(file) && await alike(fs.readFileSync(file), picture, size)) {
        console.log(`${id}/${name}: as before`);
        continue;
      }
      fs.mkdirSync(path.dirname(file), {recursive: true});
      fs.writeFileSync(file, picture);
      console.log(`${id}/${name}: ${Math.round(picture.length / 1024)} KB`);
    }
  }
  await Promise.all(Array.from({length: Number(args.jobs)}, work));
  await close();
}

// The row of small phones in the README of [id].
const rows = id => {
  const at = `${looks[id].package}/screenshots/stint`, home = 'https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/';
  const phones = MODES.map(mode => ['<p>', ...Object.entries(PAGES).map(([page, title]) =>
    `<a href="${home}?look=${id}&page=${page}"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/${at}/${page}_${mode}.webp" width="96" alt="${title}, ${mode} mode"></a>`),
  '</p>'].join('\n')).join('\n');
  return `[Stint](${home}?look=${id}), a sample app for planning a team's work, in light and dark mode:\n\n${phones}\n`;
};

// The words: a README's alt texts and its row of small phones, and the descriptions of a pubspec's screenshots.
if (!args.out) {
  for (const id of new Set(jobs.map(job => job.id))) {
    const folder = new URL(looks[id].package + '/', packages);
    const readme = new URL('README.md', folder), pubspec = new URL('pubspec.yaml', folder);
    const old = /^(\[Stint\]\(\S+\)|Stint), a sample app[^:]*:\n\n(<p>\n(<a .*\n)+<\/p>\n)+/m;
    let page = fs.readFileSync(readme, 'utf8'), spec = fs.readFileSync(pubspec, 'utf8');
    if (!old.test(page)) throw new Error(`${looks[id].package}/README.md has no row of Stint's pages`);
    page = page.replace(old, () => rows(id));
    for (const {name, says} of jobs.filter(job => job.id === id && !(job.name in small))) {
      const image = new RegExp(`(<img src="[^"]*/screenshots/${name}\\.webp"[^>]* alt=")[^"]*"`);
      if (!image.test(page)) throw new Error(`${looks[id].package}/README.md shows no ${name}.webp`);
      page = page.replace(image, (_, before) => `${before}${says}"`);
      const listed = new RegExp(`(- description: ).*(\\n +path: screenshots/${name}\\.webp)`);
      if (listed.test(spec)) spec = spec.replace(listed, (_, before, after) => `${before}"${says}"${after}`);
      else throw new Error(`${looks[id].package}/pubspec.yaml lists no ${name}.webp`);
    }
    fs.writeFileSync(readme, page);
    fs.writeFileSync(pubspec, spec);
  }
}
console.log(`${jobs.length} pictures of ${new Set(jobs.map(job => job.id)).size} looks`);
