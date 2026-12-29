import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;
import 'presets/polariscope_presets.dart' as recipes;
import 'settings.dart';

final sitePalettes = <RawNamedPalette>[
  for (final entry in colors.polariscopePalettes) entry.named,
];
final _styles = {for (final p in recipes.polariscopePresets) p.id: p};
final siteStyles = <String, String>{
  'default': 'Default',
  for (final MapEntry(key: id, value: p) in _styles.entries.skip(1)) id: p.name,
};

/// The theme for [style] on [palette], or in the style's own colours when
/// [palette] names none.
PolariscopeThemeData siteTheme(
  String? style,
  String? palette,
  Brightness brightness,
) {
  final p = siteStyles.containsKey(style) ? _styles[style] : null;
  final worn = colors.polariscopePalettes
      .where((entry) => entry.id == palette)
      .firstOrNull;
  if (worn == null) {
    return p?.theme(brightness) ??
        colors.polariscopePalettes.first.theme(brightness);
  }
  final base = worn.theme(brightness);
  return p?.style(base.colors) ?? base;
}

/// [siteTheme] with what the page round it has changed ([siteSettings]).
PolariscopeThemeData siteThemeOn(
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
) {
  final theme = siteTheme(style, palette, brightness);
  return [theme.colors.key, theme.colors.plate, theme.colors.stage];
}
