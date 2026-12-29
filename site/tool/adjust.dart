part of 'generate.dart';

// The Adjust section of Stint, a component's page and a preset's page: a look's
// settings as sliders, and its theme with them as code to copy (adjust.js).

/// The settings of each look that has some, which build.sh reads from the looks'
/// lists (examples/tool/site_adjust.dart) before it generates the pages.
final adjustable = () {
  final file = File.fromUri(site.uri.resolve('../build/site-adjust.json'));
  return file.existsSync()
      ? readJson(file.uri).cast<String, Json>()
      : <String, Json>{};
}();

/// Which setting is seen on which component's page (tool/adjust_acts.mjs).
final _acts = () {
  final file = File.fromUri(site.uri.resolve('adjust_acts.json'));
  return file.existsSync() ? readJson(file.uri) : <String, dynamic>{};
}();

/// Where adjust.js writes what is changed: in the samples' own code no name is
/// like it.
const _changedPlace = 'whatIsChanged()';

/// What a call is given, in its brackets, up to two calls deep.
const _call = r'\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)';

/// Whether the app of [look] takes its settings itself, and no theme.
bool _takesSettings(Json look) => (look['theme'] as String).endsWith('App');

/// The [sample] of [look] with the app's themes changed by `adjusted`, whose body
/// adjust.js fills in. A look whose app takes the settings itself has them in the
/// app's own arguments.
String _adjustedSample(Json look, String sample) {
  final theme = look['theme'] as String;
  if (_takesSettings(look)) {
    return sample.replaceFirst(
      RegExp(r'runApp\(\s*(const )?\w+App\([\s\S]*\),?\s*\);'),
      'runApp($_changedPlace);',
    );
  }
  final changed = sample
      .replaceAllMapped(
        RegExp(
          '\\b(light|dark|theme|darkTheme): ((?:themeFor|(?:$theme|preset)\\.\\w+)$_call)',
        ),
        (m) => '${m[1]}: adjusted(${m[2]})',
      )
      .replaceAllMapped(
        RegExp('\\bdata: (preset\\.\\w+$_call)'),
        (m) => 'data: adjusted(${m[1]})',
      );
  if (!changed.contains('adjusted(')) {
    throw StateError(
      '${look['name']}: its sample gives its app no theme to change:\n$sample',
    );
  }
  return changed.replaceFirst(
    'void main()',
    '/// What is changed in the style.\n$theme adjusted($theme theme) => $_changedPlace;\n\nvoid main()',
  );
}

/// The [sample] with a palette that is drawn for its [style] taken from the
/// style's own list. The recipe's function goes through every style's, and would
/// bring them all into the code.
String _ownPalettes(String look, String style, String sample) {
  final list = style.replaceAllMapped(
    RegExp('_(.)'),
    (m) => m[1]!.toUpperCase(),
  );
  return sample.replaceAllMapped(
    RegExp(r"preset\.\w+PresetPalette\(\s*'(\w+)',\s*brightness,?\s*\)"),
    (m) =>
        "preset.${list}Palettes.firstWhere((p) => p.id == '${m[1]}').${look == 'minimal' ? 'theme' : 'colors'}(brightness)",
  );
}

/// What the app of a look without a theme is given beside the settings.
List<String> _givenBeside(String id, String style, String palette) {
  final look = looks[id]!;
  if (!_takesSettings(look)) return const [];
  final own = ((look['paletteOptions'] as List).first as Json)['id'];
  return [
    if (palette != 'preset' && palette != own) 'accent: accent',
    "home: const Center(child: Text('Hello'))",
  ];
}

/// Every adjustable look's code whole, in each style and palette: as the style
/// is, and with the place for what is changed.
final _adjustPrograms = setSamples({
  for (final id in adjustable.keys)
    for (final style in (looks[id]!['styles'] as Json).keys)
      for (final palette in ['preset', ...palettesOf(looks[id]!, style)])
        if (_ownPalettes(id, style, presetSamples['$id/$style/$palette']!)
            case final sample) ...{
          '$id/$style/$palette/own': _wholeSample(
            id,
            looks[id]!,
            style,
            sample,
            palette: palette,
          ),
          '$id/$style/$palette/changed': _wholeSample(
            id,
            looks[id]!,
            style,
            _adjustedSample(looks[id]!, sample),
            palette: palette,
            adjusted: true,
          ),
        },
}, width: 80);

/// [_adjustPrograms] of [key], which has the place for what is changed once.
String _changedProgram(String key) {
  final program = _adjustPrograms['$key/changed']!;
  if (_changedPlace.allMatches(program).length != 1) {
    throw StateError('$key: its code has no place for what is changed');
  }
  return program;
}

/// The code of [preset] with the place for what is changed, or null where its
/// look has no settings.
String? adjustedPreset(Preset preset) => adjustable.containsKey(preset.look)
    ? _changedProgram('${preset.look}/${preset.style}/preset')
    : null;

/// Writes `adjust/<look>.json`, the sliders and the code of their stops, and
/// `adjust/<look>-code.json`, the look's code in each style and palette, which a
/// page asks for once somebody has changed something.
void renderAdjust() {
  for (final MapEntry(key: id, value: settings) in adjustable.entries) {
    final look = looks[id]!;
    write(
      File.fromUri(output.uri.resolve('adjust/$id.json')),
      jsonEncode({
        ...settings,
        'acts': {
          for (final MapEntry(key: slug, :value)
              in ((_acts[id] as Json?) ?? const {}).entries)
            slug: (value! as Json)['seen'],
        },
      }),
    );
    write(
      File.fromUri(output.uri.resolve('adjust/$id-code.json')),
      jsonEncode({
        for (final style in (look['styles'] as Json).keys)
          for (final palette in ['preset', ...palettesOf(look, style)])
            '$style/$palette': {
              'own': _adjustPrograms['$id/$style/$palette/own'],
              'changed': _changedProgram('$id/$style/$palette'),
              'beside': _givenBeside(id, style, palette),
            },
      }),
    );
  }
}

/// The section, which adjust.js fills: hidden until it does. [density] is the
/// page's own control for it, where it has one. [folded], it opens from its
/// title, which names the settings, or says how many are changed. In a window
/// too small for it and an example it docks at the foot, where Done closes it.
/// [opens], the page's component opens something.
String adjustSection({
  String density = '',
  bool folded = false,
  bool opens = false,
  String heading = 'h3',
}) {
  const reset =
      '<button type="button" class="adjust-reset" hidden>Reset</button>';
  final bar =
      '<div class="adjust-bar"><div class="adjust-copy" hidden><button type="button" class="copy">Copy theme</button><pre tabindex="0" aria-label="The theme in Dart" hidden><code></code></pre></div>${folded ? reset : ''}<button type="button" class="adjust-done">Done</button></div>';
  final body = '<div class="adjust-rows"></div>$density$bar';
  return folded
      ? '<details class="adjust" id="adjust"${opens ? ' data-opens' : ''} hidden><summary><span class="prow-label">Adjust</span><span class="adjust-count"></span></summary><div class="adjust-body"><div class="sg-head"><h2 class="sg-title">Adjust</h2></div>$body</div></details>'
      : '<div class="adjust sgroup" id="adjust" hidden><div class="sg-head"><$heading class="sg-title">Adjust</$heading>$reset</div>$body</div>';
}
