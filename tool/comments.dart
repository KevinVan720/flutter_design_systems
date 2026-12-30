// Counts what a package's doc comments still have to lose, and holds the packages that are done to it.
//
//   dart tool/comments.dart [--list] [--json] [<package directory>...]
//
// A comment says in one sentence what a thing is, and more only where that changes what somebody does. Counted are, for
// every package or those given:
//
//   - words that only this repository uses (_ours), outside code and names in brackets;
//   - contrast numbers;
//   - what a thing was in an earlier version, which belongs in the changelog;
//   - comments of more than _mostLines lines, examples, tables and lines of names alone left out;
//   - comments with an empty line and another comment after them: they belong to nothing, and dartdoc prints them on
//     what the other one stands on;
//   - names in brackets that neither the package has, nor ui_core, nor Flutter. Whether a member is one of the type it
//     is named with, such as [RawStyle.fill], tool/doc_examples.dart asks.
//
// Files copied from Flutter or from elsewhere (_copied) are left out. The packages in tool/comments_done.txt have
// nothing of it: there it lists each and exits 1. --list lists them for every package named, --json gives them to
// another tool. Run it from the repository's root after flutter pub get.
import 'dart:convert';
import 'dart:io';

const _mostLines = 8;

/// Files and folders copied from elsewhere, whose comments stay as they came.
const _copied = [
  // Google's material_color_utilities.
  'packages/ui_core/lib/src/internal/hct.dart',
  // AndroidX's graphics-shapes.
  'packages/material_expressive_ui/lib/src/material_expressive/parts/shape/graphics/',
];

/// A word as it stands in a comment, and what a reader would call it.
final _ours = <(RegExp, String)>[
  for (final (pattern, instead) in [
    (r'glyphs?', 'icon'),
    (
      r'(?:a|an|the|this|that|its|their|each|every|any|one|own|other|which) parts?(?! of\b)|parts',
      'component',
    ),
    (
      r'(?:a|the|this|that|every|each|your|own|other|which|any) looks?(?! (?:at|like|right|the|for|as|up)\b)|look.s own',
      'design system',
    ),
    (
      r'(?:its|their|the|no|a few|own) words|words (?:on|under|over|beside)',
      'text, label',
    ),
    (r'foot(?! ?(?:note|er))', 'bottom, end'),
    (
      r'(?:act|action|main|command|chevron|filled|glazed|pearl|gel|jade|moulded|split) keys?|keys? (?:face|cap)s?|the key.s (?:face|words|glyph|edge)',
      'button',
    ),
    (r'(?:main|one|own|the|an|other|app.s) acts?', 'action'),
    (r'(?:the|its|a|every|any|own) grounds?', 'background'),
    (
      r'(?:its|the|own|text|reading|quiet|second) inks?|inks?',
      'colour, text colour',
    ),
    (r'gels?|beads?|porcelain|ruby', 'accent colour, button, error colour'),
    (r'(?:the|its|a|recessed|sunken|pressed) wells?', 'field, recessed area'),
    (r'(?:the|its|a|own) faces?', 'surface'),
    (r'at rest', 'by default'),
    (r'mould(?:s|ed)?', 'drawn'),
    (r'editions?', 'version'),
    (r'by (?:day|night)|day mode|night mode', 'light mode, dark mode'),
    (r'house (?:style|words?)', ''),
  ])
    (
      RegExp('(?<![\\w-])(?:$pattern)(?![\\w-])', caseSensitive: false),
      instead,
    ),
];

final _contrast = RegExp(
  r'(?<![-\d.])(?:[2-9]|1\d|2[01])(?:\.\d+)?\s?(?::|to)\s?1(?![\d.:])|(?<![\d.])1\.\d+\s?:\s?1(?!\d)',
);
final _before = RegExp(
  r'\b(?:since|before|until|as of) (?:version )?\d+\.\d+(?:\.\d+)?\b|\bthe name it had\b',
);
final _fence = RegExp(r'`{3}.*?`{3}', dotAll: true);
final _code = RegExp(r'`[^`]*`|\[[^\]]*\]|\{@[^}]*\}|https?:\S+');

typedef Fault = ({String file, int line, String what, String kind});

final _bracketed = RegExp(
  r'\[([A-Za-z_$][\w$.]*)(?:<[^\]]*>)?(?:\(\))?\](?![(\[:])',
);
final _word = RegExp(r'[\w$]+');

/// Every name in the code of the files under [directory].
Set<String> _namesIn(Directory directory) => {
  if (directory.existsSync())
    for (final file in directory.listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.dart') &&
          !file.uri.pathSegments.last.startsWith('.'))
        for (final line in file.readAsLinesSync())
          if (!line.trimLeft().startsWith('//'))
            for (final m in _word.allMatches(line)) m[0]!,
};

/// The names of ui_core, Flutter and Dart, where the workspace has them.
final _shared = () {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) throw StateError('Run flutter pub get first.');
  final packages =
      (jsonDecode(config.readAsStringSync())
              as Map<String, dynamic>)['packages']
          as List;
  return {
    for (final package in packages.cast<Map<String, dynamic>>())
      if (const {
        'ui_core',
        'flutter',
        'flutter_test',
        'sky_engine',
      }.contains(package['name']))
        ..._namesIn(
          Directory.fromUri(
            config.absolute.uri
                .resolve('${package['rootUri']}/')
                .resolve('lib/'),
          ),
        ),
  };
}();

/// The faults of the doc comments in [file], whose package has the names [own], and how many comments and words it has.
(List<Fault>, int, int) _read(File file, Set<String> own) {
  final lines = file.readAsLinesSync();
  if (lines.take(12).any((l) => l.contains('Flutter Authors'))) {
    return (const [], 0, 0);
  }
  final faults = <Fault>[];
  var comments = 0, words = 0;
  for (var i = 0; i < lines.length; i++) {
    if (!lines[i].trimLeft().startsWith('///')) continue;
    final first = i;
    final comment = <String>[];
    for (; i < lines.length && lines[i].trimLeft().startsWith('///'); i++) {
      comment.add(lines[i].trimLeft().substring(3));
    }
    comments++;
    // What stands in code or in brackets becomes blanks, so that every word keeps its place.
    String blank(Match m) => m[0]!.replaceAll(RegExp(r'[^\n]'), ' ');
    final prose = comment.join('\n').replaceAllMapped(_fence, blank);
    words += prose.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final plain = prose.replaceAllMapped(_code, blank);
    void find(RegExp pattern, String kind, String Function(String found) say) {
      for (final m in pattern.allMatches(plain)) {
        faults.add((
          file: file.path,
          line: first + 1 + '\n'.allMatches(plain.substring(0, m.start)).length,
          what: say(m[0]!.replaceAll(RegExp(r'\s+'), ' ')),
          kind: kind,
        ));
      }
    }

    // Where the code itself has parts, as a meter does, they go by that name.
    final hasParts = RegExp(r'\b\w*[pP]arts?\b').hasMatch(
      [
        if (i < lines.length) lines[i],
        for (final m in _code.allMatches(prose)) m[0]!,
      ].join(' '),
    );
    for (final (pattern, instead) in _ours) {
      if (instead == 'component' && hasParts) continue;
      find(pattern, 'ours', (found) => '"$found": $instead');
    }
    for (final m in _bracketed.allMatches(
      prose.replaceAllMapped(RegExp('`[^`]*`'), blank),
    )) {
      if (m[1]!
          .split('.')
          .every((n) => n.isEmpty || own.contains(n) || _shared.contains(n))) {
        continue;
      }
      faults.add((
        file: file.path,
        line: first + 1 + '\n'.allMatches(prose.substring(0, m.start)).length,
        what: 'there is no ${m[0]}',
        kind: 'names',
      ));
    }
    if (i + 1 < lines.length &&
        lines[i].trim().isEmpty &&
        lines[i + 1].trimLeft().startsWith('///')) {
      faults.add((
        file: file.path,
        line: first + 1,
        what: 'it belongs to nothing: an empty line and another comment follow',
        kind: 'stray',
      ));
    }
    find(_contrast, 'contrast', (found) => 'a contrast number, $found');
    find(_before, 'before', (found) => 'what it was: "$found"');
    // A line of names alone, as in a list of properties, is read at a glance.
    final long = plain
        .split('\n')
        .where(
          (l) =>
              RegExp(r'[A-Za-z]').hasMatch(l.replaceAll(' and ', ' ')) &&
              !l.trimLeft().startsWith('|'),
        )
        .length;
    if (long > _mostLines) {
      faults.add((
        file: file.path,
        line: first + 1,
        what: '$long lines, over $_mostLines',
        kind: 'long',
      ));
    }
  }
  return (faults, comments, words);
}

void main(List<String> args) {
  final given = [
    for (final a in args)
      if (!a.startsWith('--')) a.replaceFirst(RegExp(r'/+$'), ''),
  ];
  final done = File('tool/comments_done.txt')
      .readAsLinesSync()
      .map((l) => l.trim())
      .toSet();
  final directories = given.isNotEmpty
      ? given
      : [
          for (final d in Directory('packages').listSync())
            if (Directory('${d.path}/lib').existsSync()) d.path,
        ];
  final all = <Fault>[];
  var red = false;
  String row(Object name, List<Object> cells) =>
      '${'$name'.padRight(26)}${cells.map((c) => '$c'.padLeft(10)).join()}';
  final table = [
    row('', [
      'comments',
      'words',
      'our words',
      'contrast',
      'versions',
      'too long',
      'no names',
      'stray',
      '',
    ]),
  ];
  for (final directory in directories..sort()) {
    final package = directory.split('/').last;
    final faults = <Fault>[];
    final own = _namesIn(Directory('$directory/lib'));
    var comments = 0, words = 0;
    for (final file
        in Directory('$directory/lib')
            .listSync(recursive: true)
            .whereType<File>()
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path))) {
      if (!file.path.endsWith('.dart') ||
          // Written by a tool.
          file.path.endsWith('.g.dart') ||
          file.path.contains('/internal/flutter') ||
          _copied.any(file.path.startsWith)) {
        continue;
      }
      final (found, c, w) = _read(file, own);
      faults.addAll(found);
      comments += c;
      words += w;
    }
    int of(String kind) => faults.where((f) => f.kind == kind).length;
    table.add(
      row(package, [
        comments,
        words,
        for (final kind in [
          'ours',
          'contrast',
          'before',
          'long',
          'names',
          'stray',
        ])
          of(kind),
        if (done.contains(package)) 'done',
      ]),
    );
    if (done.contains(package) && faults.isNotEmpty) red = true;
    if (done.contains(package) ||
        args.contains('--list') ||
        args.contains('--json')) {
      all.addAll(faults);
    }
  }
  if (args.contains('--json')) {
    stdout.writeln(
      jsonEncode([
        for (final f in all) {'file': f.file, 'line': f.line, 'what': f.what},
      ]),
    );
    return;
  }
  for (final f in all) {
    stdout.writeln('${f.file}:${f.line}: ${f.what}');
  }
  stdout.writeln(table.join('\n'));
  if (red) exitCode = 1;
}
