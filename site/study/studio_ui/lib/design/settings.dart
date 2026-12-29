import 'package:stint_core/stint_core.dart'
    show
        LookChoice,
        LookSettings,
        LookSlider,
        cornersAt,
        cornersCode,
        shortNumber;
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart' show RawCorner, RawCornerScale;

/// What the documentation lets a reader change in Studio.
final siteSettings = LookSettings<StudioThemeData>([
  LookChoice(
    id: 'display',
    name: 'Display',
    options: const {
      'glass': 'Glass',
      'lcd': 'LCD',
      'vfd': 'Tubes',
      'ledSegment': 'LED',
      'oled': 'OLED',
    },
    read: _display,
    set: (theme, value) => value == _display(theme)
        ? theme
        : theme.copyWith(display: _displays[value]),
    code: (_, value) => {'display': 'StudioDisplayTech.$value'},
  ),
  LookChoice(
    id: 'keys',
    name: 'Keys',
    options: const {
      'cap': 'Cap',
      'mechanical': 'Mechanical',
      'rubberPad': 'Rubber',
      'membrane': 'Flat',
    },
    read: _key,
    set: (theme, value) =>
        value == _key(theme) ? theme : theme.copyWith(key: _keys[value]),
    code: (_, value) => {'key': 'StudioKeyForm.$value'},
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 3,
    to: 8,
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
    id: 'grain',
    name: 'Grain',
    from: 0,
    to: 150,
    step: 10,
    unit: '%',
    first: 'None',
    read: (theme) => theme.textureStrength * 100,
    set: (theme, value) => theme.copyWith(textureStrength: value / 100),
    code: (_, value) => {'textureStrength': shortNumber(value / 100)},
  ),
], compact: 'StudioDensity.compact');

const _displays = {
  'glass': StudioDisplayTech.glass,
  'lcd': StudioDisplayTech.lcd,
  'vfd': StudioDisplayTech.vfd,
  'ledSegment': StudioDisplayTech.ledSegment,
  'oled': StudioDisplayTech.oled,
};

/// The display of a style may have a colour of its own on the glass of one.
String _display(StudioThemeData theme) => _displays.entries
    .firstWhere((entry) => entry.value.glassTone == theme.display.glassTone)
    .key;

const _keys = {
  'cap': StudioKeyForm.cap,
  'mechanical': StudioKeyForm.mechanical,
  'rubberPad': StudioKeyForm.rubberPad,
  'membrane': StudioKeyForm.membrane,
};

String _key(StudioThemeData theme) =>
    _keys.entries.firstWhere((entry) => entry.value == theme.key).key;

RawCornerScale _corners(StudioThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: StudioThemeData.shapeLimits,
);
