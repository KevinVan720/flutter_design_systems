import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

final sitePalettes = <RawNamedPalette>[
  for (final (hue, label) in spectrumAccents)
    RawNamedPalette(
      id: hue.name,
      label: label,
      swatches: siteSwatches(null, hue.name, Brightness.light),
      darkSwatches: siteSwatches(null, hue.name, Brightness.dark),
    ),
];

/// Spectrum has one style; what an app chooses is its accent.
const siteStyles = <String, String>{'default': 'Default'};

SpectrumThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final accent = spectrumAccents
      .where((entry) => entry.$1.name == palette)
      .firstOrNull
      ?.$1;
  return brightness == Brightness.dark
      ? SpectrumThemeData.dark(accent: accent)
      : SpectrumThemeData.light(accent: accent);
}

/// The colours a Style or Palette chip draws for [style] on [palette].
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final colors = siteTheme(style, palette, brightness).colors;
  return [colors.fill(colors.accent), colors.neutral, colors.layer1];
}
