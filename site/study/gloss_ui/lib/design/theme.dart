import 'package:gloss_ui/gloss_ui.dart';
import 'package:stint_core/stint_core.dart' show shownDensity;

import 'palettes.dart' as colors;
import 'presets/porcelain.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.glossPalettes) entry.named,
];
const _styles = recipes.porcelainEditions;
final siteStyles = <String, String>{
  'default': 'Default',
  for (final id in _styles.keys.skip(1))
    id: id[0].toUpperCase() + id.substring(1),
};

GlossThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null ? GlossThemeData.jade(brightness) : p(brightness);
  }
  final base = colors.glossPalettes
      .firstWhere((entry) => entry.id == palette)
      .theme(brightness);
  return p == null ? base : p(brightness).copyWith(colors: base.colors);
}

/// [siteTheme] with the density of the platform in force ([shownDensity]).
GlossThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return theme.copyWith(
    density: shownDensity(
      context,
      theme.density,
      compact: GlossDensity.compact,
      standard: GlossDensity.standard,
    ),
  );
}

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.jade, theme.colors.page];
}
