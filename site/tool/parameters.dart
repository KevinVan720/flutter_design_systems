part of 'generate.dart';

// What a parameter is for, and what a design system's own widgets are: from the comments of the very packages the site is
// built on, so that a page never says something else than its package.

/// The comments of every library that a page names something of, read once before the first page ([readComments]).
late final PackageComments comments;

/// The library of the widget or function that [part], a component's api.json or an entry of its "also", names.
String libraryOf(String look, Json part) {
  final package = looks[look]!['package'] as String;
  return 'package:$package/${part['library'] ?? package}.dart';
}

/// The library of one of a look's own widgets, by its address on pub.dev ("parts" in looks.json).
String _ownLibrary(Json look, String name) =>
    'package:${look['package']}/${((look['parts'] as Json)[name] as String).split('/').first}.dart';

/// Reads [comments], and looks up every parameter and widget the pages show: a name that a package doesn't have, or has
/// no comment for, ends the build with its file.
Future<void> readComments() async {
  final shown = [
    for (final component in components.values)
      for (final MapEntry(key: look, value: entry) in component.api.entries)
        if (!isReference(look) && !entry.containsKey('gap'))
          for (final part in apiParts(entry)) (look, component, part),
  ];
  comments = await PackageComments.read(site.path, {
    for (final (look, _, part) in shown) libraryOf(look, part),
    for (final look in looks.values)
      for (final name in ((look['parts'] as Json?) ?? const {}).keys)
        _ownLibrary(look, name),
  });
  final faults = <String>{};
  void look(void Function() read) {
    try {
      read();
    } on FormatException catch (fault) {
      faults.add(fault.message);
    }
  }

  for (final (id, component, part) in shown) {
    for (final entry in part['parameters'] as List) {
      look(() => _parameter(id, component, part, entry as Object));
    }
  }
  for (final MapEntry(key: id, value: own) in looks.entries) {
    for (final name in ((own['parts'] as Json?) ?? const {}).keys) {
      look(() => ownLine(id, name));
    }
  }
  if (faults.isNotEmpty) throw StateError(faults.join('\n'));
}

/// What each parameter of [part] is for, by name in the page's order: the first sentence of its comment, the page's own
/// words where the package's can't stand alone, or the words that [component] has for all looks. The two libraries of
/// Flutter have theirs in api.json.
Map<String, String> parametersOf(String look, Component component, Json part) =>
    switch (part['parameters']) {
      final Json words => words.cast<String, String>(),
      final List<Object?> entries => Map.fromEntries([
        for (final entry in entries) _parameter(look, component, part, entry!),
      ]),
      _ => const {},
    };

MapEntry<String, String> _parameter(
  String look,
  Component component,
  Json part,
  Object entry,
) {
  if (entry is Json) return entry.cast<String, String>().entries.single;
  final name = entry as String;
  final widget = part['widget'] as String;
  final said = comments.ofEntry(libraryOf(look, part), widget, name);
  final words = said == null || said.isNotEmpty
      ? said
      : component.parameters[name];
  if (words == null) {
    throw FormatException(
      '${component.slug}/$look/api.json: $widget ${said == null ? 'has no "$name"' : 'has no comment on "$name", nor has component.json words for it'}',
    );
  }
  return MapEntry(name, words);
}

/// What a look's own widget [name] is, on the look's page: the first sentence of its comment, or the words "partLines" in
/// looks.json has where that one can't stand alone.
String ownLine(String id, String name) {
  final look = looks[id]!;
  final words = (look['partLines'] as Json?)?[name] as String?;
  if (words != null) return words;
  final said = comments.of(_ownLibrary(look, name), name);
  if (said == null || said.isEmpty) {
    throw FormatException(
      'looks.json: ${look['package']} has no ${said == null ? '' : 'comment on '}$name',
    );
  }
  return said;
}
