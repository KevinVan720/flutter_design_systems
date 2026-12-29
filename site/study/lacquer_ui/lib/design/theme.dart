import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:stint_core/stint_core.dart' show shownDensity;

import 'palettes.dart' as colors;
import 'presets/lacquer_presets.dart' as recipes;
import 'presets/ocean_drive.dart';
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.lacquerPalettes) entry,
];
final _styles = {for (final p in recipes.lacquerPresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

/// The palettes drawn for one style, by the style's id: they stand in place of
/// [sitePalettes] there. The style's own colours come before them.
final siteStylePalettes = <String, List<RawNamedPalette>>{
  'ocean_drive': [
    for (final hotel in OceanDrive.values.skip(1))
      RawNamedPalette(
        id: 'ocean_drive_${hotel.name}',
        label: hotel.label,
        swatches: colors.paletteSwatches(
          oceanDrive(Brightness.light, hotel).colors,
        ),
        darkSwatches: colors.paletteSwatches(
          oceanDrive(Brightness.dark, hotel).colors,
        ),
      ),
  ],
};

LacquerThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  if (style == 'ocean_drive') {
    return oceanDrive(
      brightness,
      OceanDrive.values.firstWhere(
        (hotel) => palette == 'ocean_drive_${hotel.name}',
        orElse: () => OceanDrive.flamingo,
      ),
    );
  }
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

/// [siteTheme] with what the page round it has changed ([siteSettings]) and the
/// density of the platform in force ([shownDensity]).
LacquerThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteSettings.on(context, siteTheme(style, palette, brightness));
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
