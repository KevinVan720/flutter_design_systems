part of 'generate.dart';

// The Presets pages: every style of every look as a picture of the same screen,
// and a page for each with the style live, what it changes and its whole code.

/// A style of a look, as the Presets pages show it.
class Preset {
  Preset(this.look, this.style);

  /// The look's and the style's ids.
  final String look, style;

  late final Json _look = looks[look]!;
  late final name = _look['styles'][style] as String;
  late final lookName = _look['name'] as String;

  /// Whether it is the look as it ships.
  late final isDefault = style == (_look['styles'] as Map).keys.first;

  /// What its page is called.
  late final title = isDefault
      ? '$name, how $lookName looks without a preset'
      : '$name, a preset of $lookName';

  /// The kit it is after.
  late final credit = (_look['styleCredits'] as Json?)?[style] as Json?;

  /// What Stint draws for it by itself, which its code doesn't bring.
  late final note = (_look['styleNotes'] as Json?)?[style] as String?;

  /// What it is, in one sentence: from its recipe, or from looks.json where the
  /// recipe says nothing.
  late final line = isDefault
      ? lookLine(look)!
      : (_look['styleLines'] as Json?)?[style] as String? ??
            _recipeLine(_look, style) ??
            (throw StateError('$look/$style needs a line in styleLines'));

  /// The one brightness it has, where it is dark or light by nature.
  late final only =
      ((_look['stylePairs'] as Json?)?[style] as List?)?.first as String?;

  /// Whether it is dark in light mode too.
  late final alwaysDark = ((_look['stylesDark'] as List?) ?? const []).contains(
    style,
  );

  /// Whether only the foot of its app is dark in light mode.
  late final darkFoot = ((_look['stylesDarkFoot'] as List?) ?? const [])
      .contains(style);

  /// Whether its picture tells it from the others of its look.
  late final pictured = !((_look['stylesAlike'] as List?) ?? const []).contains(
    style,
  );

  /// What its picture and its preview open Stint on.
  late final view = _look['presetView'] as String? ?? 'page=today';

  late final path = 'presets/$look/$style';

  /// Its picture, taken by preset_pictures.mjs.
  String picture(String mode) => 'assets/presets/$look-$style-$mode.webp';

  late final file = '${look}_$style.dart'.replaceAll('-', '_');
  late final code = '${wholePresets['$look/$style']!}\n';

  /// How its [code] gets into an app that has an [app] widget already.
  String useIn(String app) =>
      RegExp(r'^class App extends', multiLine: true).hasMatch(code)
      ? 'copy everything but `main`, `App` and `Home`, and give your `$app` the themes as they do.'
      : 'copy everything but `main`, and give your `$app` the settings that `main` gives it.';

  /// What it changes: a setting's name, its value in the look, and here.
  late final List<List<String>> changes = [
    for (final line in ((_changes[look] as Json?)?[style] as List?) ?? const [])
      (line as List).cast<String>(),
  ];

  /// The colours a chip draws for it in light mode and in dark, and for its
  /// look.
  late final colours = _colours(style, 'day');
  late final lookColours = _colours(_first, 'day');
  late final darkColours = _colours(style, 'night');
  late final darkLookColours = _colours(_first, 'night');
  late final _first = (_look['styles'] as Map).keys.first as String;
  List<String> _colours(String of, String mode) =>
      (((swatches[look] as Json?)?['styles'] as Json?)?[of]?[only ?? mode]
              as List?)
          ?.cast<String>() ??
      const [];
}

/// What each preset changes, which build.sh reads from the looks' themes
/// (examples/tool/site_presets.dart) before it generates the pages.
final _changes = () {
  final file = File.fromUri(site.uri.resolve('../build/site-presets.json'));
  return file.existsSync() ? readJson(file.uri) : <String, dynamic>{};
}();

/// A preset's description in its look's recipe: the one beside its id or its
/// name.
String? _recipeLine(Json look, String style) {
  final source = (look['recipeSources'] as Json)[style] as String?;
  if (source == null) return null;
  final folder = site.uri.resolve(
    'study/${look['package']}/lib/design/presets/',
  );
  final recipe = _Recipe.at(folder.resolve(source.split('#').first));
  // The strings that stand from [token] on, as one.
  String words(Token? token) {
    final said = StringBuffer();
    while (token?.type == TokenType.STRING) {
      final text = token!.lexeme;
      said.write(
        text
            .substring(1, text.length - 1)
            .replaceAllMapped(RegExp(r'\\(.)'), (escaped) => escaped[1]!),
      );
      token = token.next;
    }
    return '$said';
  }

  var beside = <String>{};
  for (var token = recipe.unit.beginToken; !token.isEof; token = token.next!) {
    if (token.next?.lexeme != ':') continue;
    final given = words(token.next!.next);
    if (given.isEmpty) continue;
    switch (token.lexeme) {
      case 'id' || 'name':
        beside.add(given);
      case 'description':
        if (beside.contains(style) || beside.contains(look['styles'][style])) {
          return given;
        }
        beside = {};
    }
  }
  return null;
}

/// The presets of every look, in the groups' order.
final presets = {
  for (final group in lookGroups)
    group: [
      for (final look in group.looks)
        [
          for (final style in (look.value['styles'] as Map).keys.cast<String>())
            Preset(look.key, style),
        ],
    ],
};

/// The two pictures of [preset], of which presets.js shows one, over its name,
/// or, [named] for it, its look's.
String presetTile(Preset preset, String root, {bool named = false}) {
  final after = preset.credit?['after'] as String?;
  final day = preset.only ?? 'day';
  String source(String mode) => '$root${versioned(preset.picture(mode))}';
  return '<a class="preset-tile" href="$root${preset.path}/" data-find="${escape([preset.name, preset.lookName, ?after].join(' '))}">'
      '<span class="phone-picture"><img loading="lazy" decoding="async" alt="" width="402" height="874" src="${source(day)}"'
      '${preset.only == null ? ' data-day="${source('day')}" data-night="${source('night')}"' : ''}></span>'
      '<strong>${escape(named ? preset.lookName : preset.name)}</strong>${after == null ? '' : '<span>based on ${escape(after)}</span>'}</a>';
}

String _lightSwitch(String id) =>
    '<div class="light-switch"><span class="sr-only" id="$id">Brightness</span>${segment('theme', id, [
      ['day', 'Light'],
      ['night', 'Dark'],
    ])}</div>';

/// A group's looks, a row or two of pictures each; those with one style share
/// a row, the last.
String _presetGroup(LookGroup group, List<List<Preset>> looks) {
  String row(String title, String? link, Iterable<String> tiles) =>
      '<section class="preset-look"><div><h3>$title</h3>${link ?? ''}</div><div class="preset-grid">${tiles.join()}</div></section>';
  final alone = [
    for (final look in looks)
      if (look.length == 1) look.single,
  ];
  return '<section class="preset-group" data-group="${group.id}"><h2>${escape(group.name)}</h2><p>${escape(group.line)}</p>'
      '${[
        for (final look in looks)
          if (look.length > 1) row(escape(look.first.lookName), '<a href="../looks/${look.first.look}/">About this design system</a>', [for (final preset in look) presetTile(preset, '../')]),
        if (alone.isNotEmpty) row('In one style', null, [for (final preset in alone) presetTile(preset, '../', named: true)]),
      ].join('\n')}</section>';
}

void renderPresets() {
  final pictured = {
    for (final MapEntry(key: group, value: looks) in presets.entries)
      group: [for (final look in looks) look.where((p) => p.pictured).toList()],
  };
  int count(Iterable<List<Preset>> looks) =>
      looks.fold(0, (sum, look) => sum + look.length);
  String chip(String id, String name, int count) =>
      '<button type="button" class="filter" data-group="$id" aria-pressed="${id == 'all'}">${escape(name)} <span style="min-width:${'$count'.length}ch">$count</span></button>';
  const intro =
      'A preset gives a design system another style: its own colours, corners, text and depth. It is Dart code to copy into your app and change as you like. The pictures show Stint, a sample app for planning a team’s work. Default is how a package looks without a preset.';
  pageFile(
    'presets/index.html',
    root: '../',
    slug: 'presets',
    title: 'Presets',
    description: intro,
    files: ['presets.js'],
    content:
        '''
      <div class="page-head"><h1>Presets</h1>${pageText('../', textPath('presets'))}
      <p class="lead">$intro</p></div>
      <div class="preset-bar"><div class="filters" role="group" aria-label="Show">${chip('all', 'All', count(pictured.values.expand((l) => l)))}${[for (final MapEntry(key: group, value: looks) in pictured.entries) chip(group.id, group.name, count(looks))].join()}</div>
        ${_lightSwitch('presets-light')}
        <label class="search"><span class="search-icon" aria-hidden="true"></span><input type="search" id="find-preset" autocomplete="off" placeholder="Find a preset" aria-label="Find a preset or design system"></label></div>
      <p class="sr-only" role="status" id="preset-count"></p>
      <p id="no-preset" hidden>No preset has that name. Try a design system, such as Minimal, or what a preset is based on, such as HeroUI.</p>
      ${[for (final MapEntry(key: group, value: looks) in pictured.entries) _presetGroup(group, looks)].join('\n')}''',
  );
  textFile(textPath('presets'), [
    '# Presets',
    intro,
    for (final MapEntry(key: group, value: looks) in presets.entries) ...[
      '## ${group.name}',
      [
        for (final look in looks)
          for (final preset in look)
            '- ${textLink('${preset.name}, ${preset.lookName}', '${preset.path}.md')}${preset.credit == null || preset.line.startsWith('Based on ') ? '' : ', based on ${preset.credit!['after']}'}: ${preset.line}',
      ].join('\n'),
    ],
  ]);
  for (final look in presets.values.expand((looks) => looks)) {
    for (final preset in look) {
      _presetPage(preset, [
        for (final other in look)
          if (other != preset) other,
      ]);
    }
  }
  for (final MapEntry(key: look, value: about) in looks.entries) {
    for (final MapEntry(key: old, value: now)
        in ((about['renamedStyles'] as Json?) ?? const {}).entries) {
      _renamedPage(look, old, now as String);
    }
  }
}

/// The old address of a style that has a new name ("renamedStyles" in
/// looks.json) leads to the new one, with what it asked for.
void _renamedPage(String look, String old, String now) {
  final name = escape(looks[look]!['styles'][now] as String);
  write(File.fromUri(output.uri.resolve('presets/$look/$old/index.html')), '''
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$name</title>
<meta name="robots" content="noindex">
<link rel="canonical" href="${docsUrl}presets/$look/$now/">
<script>location.replace('../$now/' + location.search + location.hash);</script>
<noscript><meta http-equiv="refresh" content="0; url=../$now/"></noscript>
</head>
<body>
<p>This preset is now called <a href="../$now/">$name</a>.</p>
</body>
</html>
''');
  textFile('presets/$look/$old.md', [
    'This preset is now called ${textLink(looks[look]!['styles'][now] as String, 'presets/$look/$now.md')}.',
  ]);
}

/// A setting's value on the page, a colour with a dot of it.
String _value(String value) => value.startsWith('#')
    ? '<span class="dots"><i style="background:$value"></i></span> $value'
    : escape(value);

void _presetPage(Preset preset, List<Preset> others) {
  const root = '../../../';
  final look = looks[preset.look]!;
  final package = look['package'] as String;
  final app = RegExp(r'\b([A-Z]\w*App)\(').firstMatch(preset.code)![1]!;
  final stint = '${root}stint/?look=${preset.look}&amp;preset=${preset.style}';
  // Each in the brightness the page's switch asks for (presets.js).
  String dots(List<String> day, List<String> night) =>
      '<span class="dots">${[for (final (i, colour) in day.indexed) '<i style="background:$colour" data-day="$colour" data-night="${night.elementAtOrNull(i) ?? colour}"></i>'].join()}</span>';
  final repaints =
      !preset.isDefault && '${preset.colours}' != '${preset.lookColours}';
  // A preset that is a matter of colours tells them one by one.
  final told = preset.changes.any((change) => change[2].startsWith('#'));
  final changes = [
    if (repaints && !told)
      '<div><dt>Colours</dt><dd>${dots(preset.lookColours, preset.darkLookColours)} <span aria-hidden="true">→</span><span class="sr-only">to</span> ${dots(preset.colours, preset.darkColours)}</dd></div>',
    for (final [name, from, to] in preset.changes.take(
      repaints && !told ? 5 : 6,
    ))
      '<div><dt>${escape(name)}</dt><dd>${_value(from)} <span aria-hidden="true">→</span><span class="sr-only">to</span> ${_value(to)}</dd></div>',
  ];
  final credit = preset.credit;
  final code = highlight.parse(preset.code.trimRight(), language: 'dart');
  final adjusts = adjustable.containsKey(preset.look);
  write(
    File.fromUri(output.uri.resolve('${preset.path}/${preset.file}')),
    preset.code,
  );
  pageFile(
    '${preset.path}/index.html',
    root: root,
    slug: preset.path,
    title: preset.title,
    description: preset.line,
    files: ['phone.css', 'phone.js', 'keyboard.js', 'adjust.js', 'presets.js'],
    content:
        '''
      <div class="breadcrumb"><a href="../../">Presets</a> <span aria-hidden="true">/</span> <a href="${root}looks/${preset.look}/">${escape(preset.lookName)}</a></div>
      <div class="page-head"><h1>${escape(preset.name)}</h1>${pageText(root, '${preset.path}.md')}
      <p class="lead">${escape(preset.line)}</p></div>
      ${actions(['<button type="button" class="primary-link" data-copy-preset>Copy code</button>', '<a class="second-link" data-stint href="$stint">Open in Stint <span aria-hidden="true">→</span></a>', if (adjusts) '<button type="button" class="second-link adjust-open" aria-expanded="false" aria-controls="adjust">Adjust</button>'])}
      <div class="preset-page">
        <div class="preset-live" data-look="${preset.look}" data-style="${preset.style}" data-view="${escape(preset.view)}"${look['wasm'] == true ? ' data-examples="${examplesOf(look)}"' : ''}${preset.only == null ? '' : ' data-only="${preset.only}"'}${preset.alwaysDark ? ' data-dark' : ''}${preset.darkFoot ? ' data-dark-foot' : ''}>
          <div class="preset-tools"><div><span class="sr-only" id="preset-device">Device</span>${segment('width', 'preset-device', [
          ['phone', 'Phone', 'phone'],
          ['desktop', 'Desktop', 'monitor'],
        ])}</div>${preset.only == null ? _lightSwitch('preset-light') : ''}</div>
          <div class="preset-stage"><div class="preset-frame" aria-busy="true"><div class="frame"><iframe title="Stint in ${escape(preset.name)}"></iframe></div></div></div>
          <noscript><p><a href="$stint">Open Stint in ${escape(preset.name)}</a>. The preview requires JavaScript.</p></noscript>
        </div>
        <div class="preset-about">
          ${adjusts ? adjustSection(heading: 'h2') : ''}
          <section><h2>About</h2><dl><div><dt>Design system</dt><dd><a href="${root}looks/${preset.look}/">${escape(preset.lookName)}</a></dd></div>${credit == null ? '' : '<div><dt>Based on</dt><dd>${external(credit['url'], escape(credit['after']))} <small>${escape(credit['licence'])}</small></dd></div>'}<div><dt>Package</dt><dd><a href="https://pub.dev/packages/$package"><code>$package</code></a></dd></div></dl></section>
          ${changes.isEmpty ? '' : '<section><h2>What it changes</h2><dl>${changes.join()}</dl></section>'}
          <section><h2>Use it</h2><p>The code below is a small app that runs as it is. To use it in your own, add <code>$package</code>, ${inlineCode(preset.useIn(app))} You can change every value in it.</p>${preset.note == null ? '' : '<p>${escape(preset.note!)}</p>'}</section>
        </div>
      </div>
      <div class="workbench preset-code"><div class="source-head"><span class="filename">${escape(preset.file)}</span><button type="button" class="copy" data-copy-preset>Copy code</button></div><pre tabindex="0" aria-label="Dart source"><code>${code.toHtml()}</code></pre></div>
      ${others.isEmpty ? '' : '<section class="preset-look more"><h2>More of ${escape(preset.lookName)}</h2><div class="preset-grid">${[for (final other in others.where((p) => p.pictured)) presetTile(other, root)].join()}</div></section>'}''',
  );
  textFile('${preset.path}.md', [
    '# ${preset.title}',
    preset.line,
    [
      '- Design system: ${textLink(preset.lookName, textPath('looks', preset.look))}',
      if (credit != null)
        '- Based on: [${credit['after']}](${credit['url']}), ${credit['licence']}',
      '- Package: [`$package`](https://pub.dev/packages/$package), added with `flutter pub add $package`',
    ].join('\n'),
    if (preset.changes.isNotEmpty) ...[
      '## What it changes',
      [for (final [name, from, to] in preset.changes) '- $name: $from → $to']
          .join('\n'),
    ],
    '## Its code',
    'It is a small app that runs as it is. To use it in your own, ${preset.useIn(app)}${preset.note == null ? '' : ' ${preset.note}'}',
    codeBlock(preset.code),
  ]);
}
