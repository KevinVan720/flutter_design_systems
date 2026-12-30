// Keeps the design systems' READMEs in one short form, and what stands in more than one place the same.
//
//   dart tool/readmes.dart [--write] [<package directory>...]
//
// Without a directory it checks every design system of site/looks.json. A README has what a reader wants before they
// install the package: what it is, pictures, a first app and the components. Everything else stands on the design
// system's page on the documentation site, site/look_pages/<design system>.md. Checked are:
//
//   - the sections, their names and their order, and at most _mostWords words, code and pictures left out;
//   - the opening: the pubspec's description, then the first paragraph of the design system's page;
//   - the table of components: those of the documentation site, by its groups and its names;
//   - the description in the repository's own README.
//
// With --write the last three are written. The row of Stint's pages is written with its pictures, by
// site/tool/package_pictures.mjs. Run it from the repository's root. It exits 1 and lists what is wrong.
import 'dart:convert';
import 'dart:io';

typedef Json = Map<String, dynamic>;

const _sections = [
  'Install',
  'A first app',
  'Components',
  'Documentation',
  'Licence',
];
const _mostWords = 450;

/// The sentence a pubspec's description ends with where a company's design is followed. A README says it in full.
final _rights = RegExp(r' (Independent, n|N)ot affiliated with [^.]*\.');

final _opening = RegExp(r'^(# \w+\n\n)(.*?)(?=\n\n(<p>|\[))', dotAll: true);
final _table = RegExp(
  r'^\| Group \| Components \|\n(\|.*\n)+',
  multiLine: true,
);

Json _json(String path) => jsonDecode(File(path).readAsStringSync()) as Json;

/// [text] in lines of at most 120 characters, as the READMEs have them.
String _lines(String text) {
  final lines = <String>[];
  for (final word in text.split(RegExp(r'\s+'))) {
    if (lines.isEmpty || lines.last.length + word.length >= 120) {
      lines.add(word);
    } else {
      lines.last += ' $word';
    }
  }
  return lines.join('\n');
}

/// Every component of the documentation site under its group, in the site's order.
String _components() {
  const at = 'site/examples/lib/components';
  final all =
      [
        for (final d in Directory(at).listSync().whereType<Directory>())
          if (File('${d.path}/component.json').existsSync())
            (
              about: _json('${d.path}/component.json'),
              name: File('${d.path}/content.md')
                  .readAsLinesSync()
                  .first
                  .substring(2),
            ),
      ]..sort(
        (a, b) => (a.about['order'] as int).compareTo(b.about['order'] as int),
      );
  final groups = <String, List<String>>{};
  for (final (:about, :name) in all) {
    (groups[about['group'] as String] ??= []).add(name.toLowerCase());
  }
  return [
    '| Group | Components |',
    '|---|---|',
    for (final MapEntry(key: group, value: names) in groups.entries)
      '| $group | ${names.join(', ')} |',
    '',
  ].join('\n');
}

int _wordsIn(String readme) => readme
    .replaceAll(RegExp(r'^`{3}.*?^`{3}', multiLine: true, dotAll: true), '')
    .replaceAll(RegExp('<[^>]*>', dotAll: true), '')
    .replaceAll(RegExp(r'\]\([^)]*\)'), ']')
    .split(RegExp(r'\s+'))
    .where((word) => word.contains(RegExp('[A-Za-z0-9]')))
    .length;

void main(List<String> args) {
  final write = args.contains('--write');
  final given = {
    for (final a in args)
      if (!a.startsWith('--')) a.split('/').lastWhere((p) => p.isNotEmpty),
  };
  final looks = {
    for (final MapEntry(key: id, value: look) in _json(
      'site/looks.json',
    ).entries)
      if ((look as Json)['reference'] != true) id: look['package'] as String,
  };
  final components = _components();
  final root = File('README.md');
  var table = root.readAsStringSync();
  final wrong = <String>[];
  var count = 0;
  for (final MapEntry(key: id, value: package) in looks.entries) {
    if (given.isNotEmpty && !given.contains(package)) continue;
    count++;
    void say(String what) => wrong.add('packages/$package/README.md: $what');
    final file = File('packages/$package/README.md');
    final page = File('site/look_pages/$id.md');
    if (!page.existsSync()) {
      say('its page site/look_pages/$id.md is missing');
      continue;
    }
    final description =
        RegExp(r'^description: >-\n((?:  .*\n)+)', multiLine: true)
            .firstMatch(
              File('packages/$package/pubspec.yaml').readAsStringSync(),
            )![1]!
            .trim()
            .replaceAll(RegExp(r'\s+'), ' ');
    final about = page.readAsStringSync().trimLeft().split('\n\n').first;
    final opening = _lines('${description.replaceFirst(_rights, '')} $about');
    final row = RegExp(
      '(\\| \\[`$package`\\]\\(packages/$package\\) \\| )(.*?)( \\[Docs\\])',
    );

    var text = file.readAsStringSync();
    final before = text;
    if (write) {
      text = text
          .replaceFirstMapped(_opening, (m) => '${m[1]}$opening')
          .replaceFirst(_table, components);
      if (text != before) file.writeAsStringSync(text);
      table = table.replaceFirstMapped(
        row,
        (m) => '${m[1]}$description${m[3]}',
      );
    }
    if (_opening.firstMatch(text)?[2] != opening) {
      say('it opens with other words than its pubspec and its page');
    }
    if (_table.firstMatch(text)?[0] != components) {
      say('its components are not those of the documentation');
    }
    if (row.firstMatch(table)?[2] != description) {
      say('README.md describes it in other words than its pubspec');
    }
    final sections = [
      for (final m in RegExp(r'^#{2,} (.*)$', multiLine: true).allMatches(
        text.replaceAll(
          RegExp(r'^`{3}.*?^`{3}', multiLine: true, dotAll: true),
          '',
        ),
      ))
        m[1]!,
    ];
    if (sections.join(', ') != _sections.join(', ')) {
      say(
        'its sections are ${sections.join(', ')}, not ${_sections.join(', ')}',
      );
    }
    final words = _wordsIn(text);
    if (words > _mostWords) say('it has $words words, over $_mostWords');
  }
  if (write) root.writeAsStringSync(table);
  if (wrong.isEmpty) {
    stdout.writeln('$count READMEs have the short form.');
    return;
  }
  stdout.writeln(wrong.join('\n'));
  if (!write) {
    stdout.writeln(
      '\ndart tool/readmes.dart --write mends the openings and the tables.',
    );
  }
  exitCode = 1;
}
