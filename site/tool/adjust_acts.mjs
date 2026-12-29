// Writes site/adjust_acts.json: which setting under Adjust changes something on which component's page. A page shows only
// those, for a slider that changes nothing in sight looks broken. Run it when the settings of a design system or the
// examples change; --check, which the site's checks run, says for which that is so.
//
//   node site/tool/adjust_acts.mjs [--looks a,b] [--only button,card] [--table file] [--check]
//
// It reads the settings that the last build found (build/site-adjust.json) and measures each component whose example, or
// whose design system's settings, have changed since; or all of --looks, or those of --only: site/examples/tool/adjust_acts.dart
// draws the component's first example with every setting. A whole design system takes some minutes. --table writes elsewhere.
import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import {existsSync, mkdirSync, readFileSync, writeFileSync} from 'node:fs';
import {dirname, join} from 'node:path';
import {fileURLToPath} from 'node:url';
import {parseArgs} from 'node:util';

const {values: args} = parseArgs({options: {
  looks: {type: 'string'}, only: {type: 'string'}, table: {type: 'string'}, check: {type: 'boolean'},
}});
const site = join(dirname(fileURLToPath(import.meta.url)), '..');
const table = args.table || join(site, 'adjust_acts.json');
const examples = join(site, 'examples');
const json = path => JSON.parse(readFileSync(path, 'utf8'));
const settings = json(join(site, '../build/site-adjust.json'));
const measured = existsSync(table) ? json(table) : {};

// The examples of [look] that are drawn: the first of each component.
function drawn(look) {
  const routes = readFileSync(join(examples, 'lib/generated', look + '.dart'), 'utf8');
  const first = new Map();
  for (const [, slug, example] of routes.matchAll(/^ {4}'([\w-]+)\/([\w-]+)':/gm)) {
    if (!first.has(slug)) first.set(slug, join(examples, 'lib/components', slug, look, example.replaceAll('-', '_') + '.dart'));
  }
  return first;
}

// What the measure of an example of [look] rests on: the settings with their values, and its code. Comments, and how the
// code is set, change nothing.
function basis(look, example) {
  const rests = settings[look].settings.map(({id, kind, values, goneWith}) => [id, kind, values, goneWith]);
  const code = readFileSync(example, 'utf8').replace(/^\s*\/\/.*$/gm, '').replace(/[\s,]+/g, '');
  return createHash('sha256').update(JSON.stringify(rests) + code).digest('hex').slice(0, 8);
}

const browser = `import 'dart:async';

class File {
  String get name => '';
  int get size => 0;
}

class FileList {
  File? item(int index) => null;
}

class HTMLInputElement {
  String type = '';
  FileList? files;
  final Stream<void> onChange = StreamController<void>().stream;
  void click() {}
}
`;

// The components of each design system that have changed since they were measured.
const changed = new Map();
for (const look of Object.keys(settings)) {
  const slugs = [...drawn(look)].filter(([slug, example]) => measured[look]?.[slug]?.of !== basis(look, example)).map(([slug]) => slug);
  if (slugs.length) changed.set(look, slugs);
}
if (args.check) {
  if (changed.size) {
    console.log('site/adjust_acts.json is not of these settings and examples:\n' + [...changed].map(([look, slugs]) =>
      look + ': ' + (slugs.length > 6 ? slugs.length + ' components' : slugs.join(', '))).join('\n') + '\nRun: node site/tool/adjust_acts.mjs');
    process.exit(1);
  }
  console.log(Object.keys(settings).length + ' design systems measured');
  process.exit(0);
}
for (const look of args.looks ? args.looks.split(',') : args.only ? Object.keys(settings) : changed.keys()) {
  const examplesOf = drawn(look);
  const slugs = args.only ? args.only.split(',').filter(slug => examplesOf.has(slug)) : args.looks ? [...examplesOf.keys()] : changed.get(look);
  if (!slugs.length) continue;
  const folder = join(examples, 'build/acts');
  mkdirSync(folder, {recursive: true});
  const [entry, out] = [join(folder, look + '_acts.dart'), join(folder, look + '.json')];
  // One design system in each run: all of them would take minutes to compile. A few examples ask the browser for a file,
  // which a test hasn't got: there they stand on a browser that never answers.
  writeFileSync(join(folder, 'web.dart'), browser);
  const own = 'package:design_system_examples/';
  writeFileSync(join(folder, look + '.dart'), readFileSync(join(examples, 'lib/generated', look + '.dart'), 'utf8')
    .replace(/^import '\.\.\/(.*?)'/gm, (line, path) => {
      const code = readFileSync(join(examples, 'lib', path), 'utf8');
      if (!code.includes("'package:web/web.dart'")) return "import '" + own + path + "'";
      const name = look + '_' + path.split('/').at(-1);
      writeFileSync(join(folder, name), code.replace("'package:web/web.dart'", "'web.dart'"));
      return "import '" + name + "'";
    }));
  writeFileSync(entry, `import '${look}.dart' as look;
import '../../tool/adjust_acts.dart';

void main() => measureActs('${look}', look.load);
`);
  const began = Date.now();
  execFileSync('flutter', ['test', '--no-pub', '--timeout=none', entry, '--dart-define=out=' + out, '--dart-define=only=' + slugs.join(',')],
    {cwd: examples, stdio: ['ignore', 'inherit', 'inherit']});
  const acts = json(out);
  const all = existsSync(table) ? json(table) : {};
  for (const slug of slugs) (all[look] ||= {})[slug] = {of: basis(look, examplesOf.get(slug)), seen: acts[slug]};
  // A component on each line, so that a change of the table can be read.
  const kept = Object.keys(all).filter(look => settings[look]).sort().map(look => {
    const there = drawn(look);
    const lines = Object.keys(all[look]).filter(slug => there.has(slug)).sort().map(slug => '  ' + JSON.stringify(slug) + ': ' + JSON.stringify(all[look][slug]));
    return JSON.stringify(look) + ': {\n' + lines.join(',\n') + '\n}';
  });
  writeFileSync(table, '{\n' + kept.join(',\n') + '\n}\n');
  console.log(look + ': ' + slugs.length + ' components in ' + Math.round((Date.now() - began) / 1000) + ' s');
}
