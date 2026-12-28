import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:stint_core/stint_core.dart' show shownDensity;
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;
import 'presets/lacquer_presets.dart' as recipes;

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.lacquerPalettes) entry,
];
final _styles = {for (final p in recipes.lacquerPresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

LacquerThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (!sitePalettes.any((entry) => entry.id == palette)) {
    return p == null
        ? LacquerThemeData.fromPalette(
            LacquerThemeData.defaultPalette,
            brightness,
          )
        : p.theme(brightness);
  }
  final base = colors.lacquerPreset(palette!, brightness);
  return p == null ? base : p.theme(brightness).copyWith(colors: base.colors);
}

/// [siteTheme] with the density of the platform in force ([shownDensity]).
LacquerThemeData siteThemeOn(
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
      compact: LacquerDensity.compact,
      standard: LacquerDensity.standard,
      fixed: style == 'deco_office',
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
  return colors.paletteSwatches(siteTheme(style, palette, brightness).colors);
}
