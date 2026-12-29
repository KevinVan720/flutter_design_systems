// The code that "Copy theme" gives: for every design system with settings, in each of its styles and palettes, as it is,
// with each setting at either end and with all of them changed, Dart finds no error in it and would set it as it stands.
//
//   node site/tool/adjust_test.mjs <docs> [<folder>]
//
// <docs> is the built site's folder. The files are written to <folder>, which is inside site/ so that Dart finds the packages.
import {execFileSync} from 'node:child_process';
import {mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync} from 'node:fs';
import {dirname, join, resolve} from 'node:path';
import {fileURLToPath} from 'node:url';

const tools = dirname(fileURLToPath(import.meta.url));
const docs = resolve(process.argv[2]);
const folder = resolve(process.argv[3] || join(tools, '../examples/build/adjusted'));
const {AdjustSection, changedPlace} = new Function(readFileSync(join(tools, 'adjust.js'), 'utf8') +
  '; return {AdjustSection, changedPlace};')();

rmSync(folder, {recursive: true, force: true});
mkdirSync(folder, {recursive: true});
const count = {};
for (const file of readdirSync(join(docs, 'adjust')).filter(name => !name.endsWith('-code.json'))) {
  const look = file.replace('.json', '');
  const data = JSON.parse(readFileSync(join(docs, 'adjust', file), 'utf8'));
  const programs = JSON.parse(readFileSync(join(docs, 'adjust', look + '-code.json'), 'utf8'));
  count[look] = 0;
  const write = (name, code) => {
    writeFileSync(join(folder, [look, name].join('_').replace(/\W/g, '_') + '.dart'), code);
    count[look]++;
  };
  for (const [key, program] of Object.entries(programs)) {
    const [style, palette] = key.split('/');
    write(key + '_own', program.own + '\n');
    const offered = data.settings.filter(setting => setting.kind !== 'ground');
    const ends = offered.flatMap(setting => (setting.kind === 'slider' ? [setting.values[0], setting.values.at(-1)] : setting.values).map(value => [setting, value]))
      .filter(([setting, value]) => value !== data.styles[style].values[setting.id]);
    const cases = palette === 'preset' ? ends.map(end => [end]) : [];
    for (const at of [0, 1]) cases.push(ends.filter((_, i) => i % 2 === at));
    cases.forEach((changed, i) => {
      if (!changed.length) return;
      const section = Object.assign(Object.create(AdjustSection.prototype), {
        data, chosen: {look, style, palette, compact: i % 2 === 1},
        values: new Map(changed.map(([setting, value]) => [setting.id, value])),
      });
      const written = section.written(program.changed, program.beside);
      // Alone, a pattern's size without a pattern.
      if (!written && changed.every(([setting]) => section.gone(setting))) return;
      if (!written) throw new Error(look + ' ' + key + ': nothing is written for ' + changed.map(([s]) => s.id));
      write(key + '_' + i, program.changed.replace(changedPlace, () => written) + '\n');
    });
  }
}
const run = (...args) => execFileSync('dart', args, {encoding: 'utf8', maxBuffer: 1 << 28});
const loose = run('format', '--output=none', '--show=changed', folder).split('\n').filter(line => line.startsWith('Changed'));
let found = '';
try { run('analyze', folder); } catch (error) { found = error.stdout; }
const errors = found.split('\n').filter(line => /^\s*(error|warning) /.test(line));
console.log(Object.entries(count).map(([look, n]) => look + ': ' + n + ' files').join(', '));
if (loose.length) console.log(loose.length + ' files dart format would change:\n' + loose.slice(0, 10).join('\n'));
if (errors.length) console.log(errors.length + ' errors:\n' + errors.slice(0, 20).join('\n'));
if (loose.length || errors.length) process.exit(1);
rmSync(folder, {recursive: true, force: true});
