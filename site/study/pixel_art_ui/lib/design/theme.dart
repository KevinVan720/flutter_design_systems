import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;
import 'presets/pixel_presets.dart' as recipes;
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.pixelPalettes) entry.named,
];
final _styles = {for (final p in recipes.pixelPresets) p.id: p};

/// The palettes drawn for one style, by the style's id: they stand in place
/// of [sitePalettes] there. The style's own colours come before them.
final siteStylePalettes = <String, List<RawNamedPalette>>{
  for (final MapEntry(key: id, value: style) in _styles.entries)
    if (style.palettes.isNotEmpty)
      id: [
        for (final palette in style.palettes.skip(1))
          RawNamedPalette(
            id: palette.id,
            label: palette.name,
            swatches: _swatches(palette.colors(Brightness.light)),
            darkSwatches: _swatches(palette.colors(Brightness.dark)),
          ),
      ],
};
List<Color> _swatches(PixelColors colors) => [
  colors.fill.face,
  colors.surface.face,
  colors.background,
];
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

/// The theme for [style] on [palette], or in the style's own colours when
/// [palette] names none.
PixelThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  if (siteStylePalettes[style] case final own?) {
    return own.any((entry) => entry.id == palette)
        ? p!.style(recipes.pixelPresetPalette(palette!, brightness))
        : p!.theme(brightness);
  }
  final worn = colors.pixelPalettes
      .where((entry) => entry.id == palette)
      .firstOrNull;
  if (worn == null) {
    return p?.theme(brightness) ?? colors.pixelPalettes.first.theme(brightness);
  }
  final base = worn.theme(brightness);
  return p?.style(base.colors) ?? base;
}

/// [siteTheme] with what the page round it has changed ([siteSettings]).
PixelThemeData siteThemeOn(
  BuildContext context,
  String? style,
  String? palette,
  Brightness brightness,
) => siteSettings.on(context, siteTheme(style, palette, brightness));

/// The colours a Style or Palette chip draws for [style] on [palette]: the
/// roles each palette's own swatches show, in their order.
List<Color> siteSwatches(
  String? style,
  String? palette,
  Brightness brightness,
) => _swatches(siteTheme(style, palette, brightness).colors);
