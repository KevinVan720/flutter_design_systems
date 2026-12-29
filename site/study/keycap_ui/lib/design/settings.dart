import 'package:keycap_ui/keycap_ui.dart';
import 'package:stint_core/stint_core.dart'
    show
        LookChoice,
        LookSettings,
        LookSlider,
        cornersAt,
        cornersCode,
        shortNumber;
import 'package:ui_core/ui_core.dart'
    show RawBand, RawCorner, RawCornerScale, RawShapeRanges;

/// What the documentation lets a reader change in Keycap.
final siteSettings = LookSettings<KeycapThemeData>([
  LookChoice(
    id: 'shape',
    name: 'Key shape',
    options: const {
      'tall': 'Tall',
      'classic': 'Classic',
      'low': 'Low',
      'flat': 'Flat',
    },
    read: _shape,
    set: (theme, value) => value == _shape(theme)
        ? theme
        : theme.copyWith(profile: _profiles[value]!.$1),
    code: (_, value) => {'profile': 'KeycapProfile.${_profiles[value]!.$2}'},
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 3,
    to: 12,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.small,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
    code: (theme, value) =>
        cornersCode('shapeScheme.corners', _corners(theme, value)),
  ),
  LookSlider(
    id: 'well',
    name: 'Well depth',
    from: 0,
    to: 6,
    step: .5,
    unit: ' px',
    first: 'Flat',
    read: (theme) => theme.wellDepth,
    set: (theme, value) => theme.copyWith(wellDepth: value),
    code: (_, value) => {'wellDepth': shortNumber(value)},
  ),
  LookChoice(
    id: 'letters',
    name: 'Letters',
    options: const {'centred': 'Centred', 'topStart': 'Top corner'},
    read: (theme) => theme.legend.name,
    set: (theme, value) =>
        theme.copyWith(legend: KeycapLegendPlacement.values.byName(value)),
    code: (_, value) => {'legend': 'KeycapLegendPlacement.$value'},
  ),
  LookChoice(
    id: 'light',
    name: 'Backlight',
    options: const {
      'own': 'As the style',
      'pink': 'Pink',
      'green': 'Green',
      'amber': 'Amber',
    },
    read: _light,
    set: (theme, value) => value == _light(theme)
        ? theme
        : theme.copyWith(
            backlight: switch (_colors[value]) {
              final color? => KeycapBacklight(
                mode: KeycapBacklightMode.under,
                color: Color(color),
              ),
              _ => theme.backlight,
            },
          ),
    code: (_, value) => {
      'backlight': switch (_colors[value]) {
        final color? =>
          'const KeycapBacklight(mode: KeycapBacklightMode.under, color: Color(0x${color.toRadixString(16).toUpperCase()}))',
        _ => 'theme.backlight',
      },
    },
  ),
], compact: 'KeycapDensity.compact');

const _profiles = {
  'tall': (KeycapProfile.sa, 'sa'),
  'classic': (KeycapProfile.classic, 'classic'),
  'low': (KeycapProfile.lowSculpted, 'lowSculpted'),
  'flat': (KeycapProfile.chiclet, 'chiclet'),
};

/// The nearest of [_profiles]: a key is as tall as its front shows.
String _shape(KeycapThemeData theme) => switch (theme.profile.front) {
  < .05 => 'flat',
  < .15 => 'low',
  < .25 => 'classic',
  _ => 'tall',
};

const _colors = {'pink': 0xFFFF3FB4, 'green': 0xFF24B47E, 'amber': 0xFFFFA726};

String _light(KeycapThemeData theme) =>
    _colors.entries
        .where((entry) => Color(entry.value) == theme.backlight.color)
        .firstOrNull
        ?.key ??
    'own';

RawCornerScale _corners(KeycapThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 8),
    small: RawBand(0, 12),
    medium: RawBand(0, 17),
    large: RawBand(0, 23),
    extraLarge: RawBand(0, 23),
  ),
);
