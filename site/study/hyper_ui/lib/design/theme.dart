import 'package:hyper_ui/hyper_ui.dart';

import 'palettes.dart' as colors;

final sitePalettes = colors.hyperPalettes;

final Map<String, (String, HyperFeel, HyperBarPlace)> _styles = {
  'default': ('Default', const HyperFeel(), HyperBarPlace.floating),
  // Tighter corners, a bar at the foot, cards that stay where they are.
  'compact': (
    'Compact',
    const HyperFeel(corners: 0.6, give: HyperGive.none),
    HyperBarPlace.fixed,
  ),
};

final siteStyles = <String, String>{
  for (final MapEntry(key: id, value: (name, _, _)) in _styles.entries)
    id: name,
};

/// Hyper in [style] with the accent of [palette], for [brightness].
HyperThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final (_, feel, bar) = _styles[style] ?? _styles['default']!;
  final own = feel.copyWith(
    accent: palette == null || palette == 'blue'
        ? null
        : colors.hyperPaletteAccent(palette, brightness),
  );
  final levers = HyperFeel.standard.merge(own);
  return brightness == Brightness.dark
      ? HyperThemeData.dark(feel: levers, bar: bar)
      : HyperThemeData.light(feel: levers, bar: bar);
}

/// The colours a Style or Palette chip draws for [palette].
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) => colors.paletteSwatches(palette, brightness);
