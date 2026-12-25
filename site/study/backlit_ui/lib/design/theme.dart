import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

final sitePalettes = <RawNamedPalette>[
  for (final p in backlitPalettes)
    RawNamedPalette(
      id: p.id,
      label: p.label,
      swatches: [p.lamps.upper, p.lamps.lower, BacklitColors.light.wall],
      darkSwatches: [p.lamps.upper, p.lamps.lower, BacklitColors.dark.wall],
    ),
];

const siteStyles = <String, String>{
  'default': 'Default',
  'quiet': 'Quiet',
  'plain': 'Plain',
};

BacklitThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final lamps = backlitPalettes
      .firstWhere(
        (entry) => entry.id == palette,
        orElse: () => backlitPalettes.first,
      )
      .lamps;
  final effects = switch (style) {
    'quiet' => BacklitEffects.quiet,
    'plain' => BacklitEffects.plain,
    _ => BacklitEffects.full,
  };
  return brightness == Brightness.dark
      ? BacklitThemeData.dark(lamps: lamps, effects: effects)
      : BacklitThemeData.light(lamps: lamps, effects: effects);
}

/// The colours a Style or Palette chip draws for [style] on [palette].
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.lamps.upper, theme.lamps.lower, theme.colors.wall];
}
