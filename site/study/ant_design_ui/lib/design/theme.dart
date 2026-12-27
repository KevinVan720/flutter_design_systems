import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

final sitePalettes = <RawNamedPalette>[
  for (final (hue, label) in antPrimaries)
    RawNamedPalette(
      id: hue.name,
      label: label,
      swatches: siteSwatches(null, hue.name, Brightness.light),
      darkSwatches: siteSwatches(null, hue.name, Brightness.dark),
    ),
];

/// Ant Design has one style; what an app chooses is its colour, its corners and
/// how close things stand.
const siteStyles = <String, String>{'default': 'Default'};

AntThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness, {
  AntDensity density = AntDensity.standard,
}) {
  final hue =
      antPrimaries.where((entry) => entry.$1.name == palette).firstOrNull?.$1 ??
      AntHue.blue;
  return brightness == Brightness.dark
      ? AntThemeData.dark(primary: hue.color, density: density)
      : AntThemeData.light(primary: hue.color, density: density);
}

/// The colours a Style or Palette chip draws for [style] on [palette].
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final colors = siteTheme(style, palette, brightness).colors;
  return [colors.primary.base, colors.layout, colors.sider];
}
