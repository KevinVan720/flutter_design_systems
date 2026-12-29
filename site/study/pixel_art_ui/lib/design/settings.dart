import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookObject, LookSettings, LookSlider, LookSwitch, shortNumber;

/// What the documentation lets a reader change in Pixel. Its corners are steps
/// of its pixels, so they have no radius; and larger pixels are a style, for
/// the words grow with them and a page is arranged anew.
final siteSettings = LookSettings<PixelThemeData>(
  [
    LookSlider(
      id: 'keys',
      name: 'Key height',
      from: 0,
      to: 4,
      step: 1,
      first: 'Flat',
      read: (theme) => theme.relief.band.toDouble(),
      set: (theme, value) => _with(theme, band: value.round()),
      code: (_, value) => {'relief.band': shortNumber(value)},
    ),
    LookSlider(
      id: 'cards',
      name: 'Card height',
      from: 0,
      to: 5,
      step: 1,
      first: 'Flat',
      read: (theme) => theme.relief.drop.toDouble(),
      set: (theme, value) => _with(theme, drop: value.round()),
      code: (_, value) => {'relief.drop': shortNumber(value)},
    ),
    LookSwitch(
      id: 'shading',
      name: 'Shading',
      read: (theme) => theme.relief.bevels,
      set: (theme, on) => on == theme.relief.bevels
          ? theme
          : _with(theme, bevels: on, light: on),
      code: (_, on) => {'relief.bevels': '$on', 'relief.light': '$on'},
    ),
  ],
  compact: 'PixelDensity.compact',
  objects: (theme) {
    final PixelRelief(:band, :bevels, :light, :drop) = theme.relief;
    const own = PixelRelief();
    return {
      'relief': LookObject(
        'PixelRelief',
        given: {
          if (band != own.band) 'band': '$band',
          if (bevels != own.bevels) 'bevels': '$bevels',
          if (light != own.light) 'light': '$light',
          if (drop != own.drop) 'drop': '$drop',
        },
      ),
    };
  },
);

PixelThemeData _with(
  PixelThemeData theme, {
  int? band,
  int? drop,
  bool? bevels,
  bool? light,
}) {
  final own = theme.relief;
  return theme.copyWith(
    relief: PixelRelief(
      band: band ?? own.band,
      bevels: bevels ?? own.bevels,
      light: light ?? own.light,
      drop: drop ?? own.drop,
    ),
  );
}
