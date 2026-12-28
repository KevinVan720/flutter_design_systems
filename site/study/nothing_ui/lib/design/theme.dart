import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

final sitePalettes = <RawNamedPalette>[
  for (final p in nothingPalettes)
    RawNamedPalette(
      id: p.id,
      label: p.label,
      swatches: siteSwatches(null, p.id, Brightness.light),
      darkSwatches: siteSwatches(null, p.id, Brightness.dark),
    ),
];

const siteStyles = <String, String>{
  'default': 'Dots and slab',
  'plain': 'Plain',
  'square': 'Square',
};

NothingThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final accent = nothingPalettes
      .where((entry) => entry.id == palette)
      .firstOrNull
      ?.accent;
  final plain = style == 'plain';
  final make = brightness == Brightness.dark
      ? NothingThemeData.dark
      : NothingThemeData.light;
  return make(
    accent: accent,
    titles: plain ? NothingTitles.plain : NothingTitles.slab,
    figures: plain ? NothingFigures.plain : NothingFigures.dots,
    corners: style == 'square'
        ? const NothingCorners.all(4)
        : const NothingCorners(),
  );
}

/// [siteTheme] with the density of the platform in force: compact in a
/// computer's wide window, as the look's own rule has it ([NothingDensity.of]),
/// which asks the reader's device.
NothingThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) => siteTheme(style, palette, brightness).copyWith(
  density: switch (RawPlatformScope.of(context)) {
    TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux
        when MediaQuery.sizeOf(context).width >= 900 =>
      NothingDensity.compact,
    _ => NothingDensity.comfortable,
  },
);

/// The colours a Style or Palette chip draws for [style] on [palette].
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final colors = siteTheme(style, palette, brightness).colors;
  return [colors.accent, colors.main, colors.card, colors.page];
}
