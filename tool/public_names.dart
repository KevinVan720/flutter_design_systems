// Checks that a look's README and its doc comments name only what a reader can use from the look's own library.
//
//   dart tool/public_names.dart [<package directory>...]
//
// Without a directory it checks every look under packages/. For each it takes the type names the README sets as code (its
// Dart samples and its `code spans`) and lets the analyzer resolve them:
//
//   - A name of ui_core's must come with the look's library, package:<look>/<look>.dart: the README says that one import
//     is enough, and a setting that takes a RawTypeface can't be written without the name.
//   - Any other name must be Flutter's or in one of the look's libraries, so a renamed or removed part doesn't stay in
//     the README. _others lists the few that are neither.
//
// A doc comment on something the look's library exports hands the reader a name of ui_core's in a Dart sample or in a
// sentence such as "In a `RawForm` give it a validator" (_told); the library must export that name too. A comment that
// only says what a part is built on may name what it likes.
//
// Run it from the repository's root after flutter pub get. It exits 1 and lists the names it did not find.
import 'dart:convert';
import 'dart:io';

/// The packages the looks are built on: their READMEs name Flutter's and their own types only.
const _cores = {'ui_core', 'ui_core_test', 'ui_core_review'};

/// Names a README may use that no library here holds.
const _others = {
  // Pages and tokens of the reader's own app, in the samples.
  'Home', 'MyBrand', 'NewList', 'Today',
  // Other packages: flutter_localizations, go_router, lucide_icons_flutter, material_symbols_icons and video_player.
  'GlobalMaterialLocalizations', 'StatefulShellRoute', 'LucideIcons', 'Symbols',
  'VideoPlayer',
  // What a part stands for elsewhere: a component of Carbon for React, a shape of SwiftUI.
  'Layer', 'ConcentricRectangle',
};

final _fence = RegExp(r'^ *```(\w*)\n([\s\S]*?)^ *```$', multiLine: true);
final _span = RegExp(r'`([^`\n]+)`');
final _string = RegExp(r"'(?:[^'\\\n]|\\.)*'");
final _comment = RegExp(r'//.*$', multiLine: true);

/// The widgets of ui_core's that an app puts in its own tree beside a look's parts.
const _placed = {
  'RawCommandShortcut',
  'RawForm',
  'RawFormField',
  'RawRadioGroupTraversal',
  'RawTapTargetScope',
};

/// A sentence that hands the reader one of them: "In a `RawForm`", "Put `RawRadioGroupTraversal` inside the group".
final _told = RegExp(
  r'(?:\b[Ii]n(?:side)? an?|\benclosing|\b[Pp]ut(?: it in)?(?: an?)?|\bunless an?|'
  r"\b(?:and|with) ui_core's) [`\[](Raw\w+)",
);

/// Names the docs of a look hand the reader before its next release exports them.
const _next = {
  'liquid_glass_design_ui': {'RawTextField'},
};

/// A declaration at the top level of a library, by its name.
final _topLevel = RegExp(
  r'^(?:(?:abstract|base|final|sealed|interface|mixin) )*'
  r'(?:class|mixin|enum|extension type|extension|typedef) (\w+)|'
  r'^(?!import|export|library|part|return)[\w<>?,. ]*?\b(\w+)(?:<[^>]*>)?\s*(?:\(|=|;)',
);

final _declared = RegExp(r'^ *class (\w+)', multiLine: true);

/// A capitalized word with a lower-case letter in it, not part of a path or of a hyphenated word.
final _name = RegExp(r'(?<![\w./-])[A-Z][A-Za-z0-9]*[a-z][A-Za-z0-9]*\b(?!-)');

/// The type names [readme] sets as code, without those its samples declare themselves.
Set<String> namesIn(String readme) => {
  for (final code in [
    for (final m in _fence.allMatches(readme))
      if (m[1] == 'dart' || m[1]!.isEmpty) m[2]!,
    for (final m in _span.allMatches(readme.replaceAll(_fence, ''))) m[1]!,
  ])
    for (final m in _name.allMatches(
      code.replaceAll(_string, "''").replaceAll(_comment, ''),
    ))
      m[0]!,
}.difference({for (final m in _declared.allMatches(readme)) m[1]!});

/// The names of ui_core's that the doc comments in [library] hand the reader, each with the top-level declaration the
/// comment is on.
Iterable<({String owner, String name})> toldIn(String library) sync* {
  final lines = library.split('\n');
  String? enclosing;
  for (var i = 0; i < lines.length; i++) {
    enclosing = _ownerAt(lines[i]) ?? enclosing;
    if (!lines[i].trimLeft().startsWith('///')) continue;
    final indented = lines[i].startsWith(' ');
    final comment = StringBuffer();
    for (; i < lines.length; i++) {
      final line = lines[i].trimLeft();
      if (!line.startsWith('///')) break;
      comment.writeln(line.substring(3));
    }
    var owner = enclosing;
    if (!indented) {
      owner = null;
      for (var j = i; j < lines.length && owner == null; j++) {
        if (lines[j].startsWith('library')) break;
        owner = _ownerAt(lines[j]);
      }
      enclosing = owner;
    }
    if (owner == null || owner.startsWith('_')) continue;
    final text = comment.toString();
    final prose = text.replaceAll(_fence, '').replaceAll(RegExp(r'\s+'), ' ');
    for (final name in {
      for (final m in _fence.allMatches(text))
        for (final n in _name.allMatches(
          m[2]!.replaceAll(_string, "''").replaceAll(_comment, ''),
        ))
          if (n[0]!.startsWith('Raw')) n[0]!,
      for (final m in _told.allMatches(prose))
        if (_placed.contains(m[1])) m[1]!,
    }) {
      yield (owner: owner, name: name);
    }
  }
}

String? _ownerAt(String line) {
  if (line.startsWith(RegExp(r'[ @/})\]]'))) return null;
  final m = _topLevel.firstMatch(line);
  return m?[1] ?? m?[2];
}

void main(List<String> args) {
  final directories = args.isNotEmpty
      ? args
      : [
          for (final d in Directory(
            'packages',
          ).listSync().whereType<Directory>())
            if (File('${d.path}/pubspec.yaml').existsSync()) d.path,
        ];
  final looks = <String, Set<String>>{};
  final told = <String, List<({String owner, String name})>>{};
  final work = Directory('.dart_tool/public_names');
  if (work.existsSync()) work.deleteSync(recursive: true);
  work.createSync(recursive: true);
  for (final directory in directories..sort()) {
    final name = RegExp(
      r'^name: (\w+)',
      multiLine: true,
    ).firstMatch(File('$directory/pubspec.yaml').readAsStringSync())![1]!;
    final readme = File('$directory/README.md');
    if (_cores.contains(name) ||
        !readme.existsSync() ||
        !File('$directory/lib/$name.dart').existsSync()) {
      continue;
    }
    final names = looks[name] = namesIn(readme.readAsStringSync());
    final docs = told[name] = [
      for (final f in Directory('$directory/lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart'))
          ...toldIn(f.readAsStringSync()),
    ];
    final asked = {
      ...names,
      for (final doc in docs) ...[doc.owner, doc.name],
    };
    void ask(String question, List<String> libraries) =>
        File('${work.path}/$name.$question.dart').writeAsStringSync(
          [
            for (final library in libraries) "import '$library';",
            'final names = [${asked.join(', ')}];',
          ].join('\n'),
        );
    ask('own', ['package:$name/$name.dart']);
    ask('core', ['package:ui_core/ui_core.dart']);
    ask('any', [
      'package:flutter/cupertino.dart',
      'package:flutter/material.dart',
      'package:flutter/rendering.dart',
      'package:flutter/services.dart',
      for (final f in Directory('$directory/lib').listSync().whereType<File>())
        if (f.path.endsWith('.dart'))
          'package:$name/${f.uri.pathSegments.last}',
    ]);
  }

  final unknown = _unknown(work.path);
  work.deleteSync(recursive: true);
  var found = 0;
  for (final MapEntry(key: look, value: names) in looks.entries) {
    final own = unknown['$look.own'] ?? const <String>{};
    final core = unknown['$look.core'] ?? const <String>{};
    final any = unknown['$look.any'] ?? const <String>{};
    for (final name in names.toList()..sort()) {
      if (own.contains(name) && !core.contains(name)) {
        found++;
        stdout.writeln(
          '$look: the README names $name of ui_core, which '
          'package:$look/$look.dart does not export.',
        );
      } else if (any.contains(name) && !_others.contains(name)) {
        found++;
        stdout.writeln(
          '$look: the README names $name, which is neither in the package nor in Flutter.',
        );
      }
    }
    final owners = <String, Set<String>>{};
    for (final (:owner, :name) in told[look]!) {
      if (own.contains(owner) || names.contains(name)) continue;
      if (_next[look]?.contains(name) ?? false) continue;
      if (own.contains(name) && !core.contains(name)) {
        owners.putIfAbsent(name, () => {}).add(owner);
      }
    }
    for (final MapEntry(key: name, value: on) in owners.entries) {
      found++;
      stdout.writeln(
        '$look: the docs of ${on.join(', ')} name $name of ui_core, which '
        'package:$look/$look.dart does not export.',
      );
    }
  }
  if (found > 0) {
    stdout.writeln(
      'Export the name from the look\'s library, or name what is there.',
    );
    exit(1);
  }
  stdout.writeln(
    '${looks.length} looks: the READMEs and docs name only what the packages hold.',
  );
}

/// The names the analyzer finds undefined in each file of [directory], by the file's name without its .dart.
Map<String, Set<String>> _unknown(String directory) {
  final run = Process.runSync(Platform.resolvedExecutable, [
    'analyze',
    '--format=json',
    directory,
  ]);
  final line = LineSplitter.split(run.stdout as String)
      .where((l) => l.startsWith('{'))
      .firstOrNull;
  if (line == null) {
    stderr.writeln('dart analyze gave no report:\n${run.stdout}${run.stderr}');
    exit(2);
  }
  final report = jsonDecode(line) as Map<String, Object?>;
  final unknown = <String, Set<String>>{};
  for (final d
      in (report['diagnostics']! as List).cast<Map<String, Object?>>()) {
    final file = ((d['location']! as Map)['file'] as String).split('/').last;
    if (d['code'] == 'uri_does_not_exist') {
      stderr.writeln(
        '$file: ${d['problemMessage']} Run flutter pub get first.',
      );
      exit(2);
    }
    if (d['code'] != 'undefined_identifier') continue;
    final name = RegExp(r"'(\w+)'")
        .firstMatch(d['problemMessage']! as String)![1]!;
    unknown
        .putIfAbsent(file.replaceFirst(RegExp(r'\.dart$'), ''), () => {})
        .add(name);
  }
  return unknown;
}
