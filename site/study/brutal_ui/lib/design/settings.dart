import 'package:brutal_ui/brutal_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider, shortNumber;

/// What the documentation lets a reader change in Brutalism.
final siteSettings = LookSettings<BrutalThemeData>([
  LookSlider(
    id: 'outline',
    name: 'Outline',
    from: 1,
    // Further, a tick box is nearly filled by its own line.
    to: 4,
    step: .5,
    unit: ' px',
    read: (theme) => theme.borderWidth,
    set: (theme, value) => theme.copyWith(borderWidth: value),
    code: (_, value) => {'borderWidth': shortNumber(value)},
  ),
  LookSlider(
    id: 'shadow',
    name: 'Shadow',
    from: 0,
    to: 10,
    step: 1,
    unit: ' px',
    first: 'None',
    read: (theme) => theme.shadow.offset.dy,
    set: (theme, value) => theme.copyWith(
      shadow: theme.shadow.copyWith(offset: Offset(value, value)),
    ),
    code: (_, value) => {
      'shadow.offset':
          'const Offset(${shortNumber(value)}, ${shortNumber(value)})',
    },
  ),
  LookChoice(
    id: 'pattern',
    name: 'Shadow pattern',
    options: const {
      'solid': 'Solid',
      'hatched': 'Hatched',
      'striped': 'Striped',
      'dotted': 'Dotted',
      'outline': 'Outline',
    },
    goneWith: ('shadow', '0'),
    read: (theme) => theme.shadow.fill.name,
    set: (theme, value) => theme.copyWith(
      shadow: theme.shadow.copyWith(
        fill: BrutalShadowFill.values.byName(value),
      ),
    ),
    code: (_, value) => {'shadow.fill': 'BrutalShadowFill.$value'},
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    where: 'From 1 px on, fields stand apart',
    from: 0,
    to: 16,
    step: 1,
    unit: ' px',
    read: _corner,
    set: (theme, value) => value == _corner(theme)
        ? theme
        : theme.copyWith(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(value),
            ),
          ),
    code: (_, value) => {
      'shape': value == 0
          ? 'const RoundedRectangleBorder()'
          : 'RoundedRectangleBorder(borderRadius: BorderRadius.circular(${shortNumber(value)}))',
    },
  ),
], compact: 'BrutalDensity.compact');

/// The corner of [theme]'s boxes, which are square where it names no shape.
double _corner(BrutalThemeData theme) => switch (theme.shape) {
  RoundedRectangleBorder(:final BorderRadius borderRadius) =>
    borderRadius.topLeft.x,
  _ => 0,
};
