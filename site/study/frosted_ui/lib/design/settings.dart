import 'package:frosted_ui/frosted_ui.dart';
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

/// What the documentation lets a reader change in Frosted Glass. A share of the
/// look's own reads in per cent: 100 % is Frosted Glass as it ships.
final siteSettings = LookSettings<FrostedThemeData>([
  LookChoice(
    id: 'glass',
    name: 'Glass',
    options: const {
      'ultraThin': 'Clear',
      'thin': 'Thin',
      'regular': 'Regular',
      'thick': 'Thick',
      'ultraThick': 'Milky',
    },
    read: (theme) => theme.thickness.name,
    set: (theme, value) =>
        theme.copyWith(thickness: FrostedGlassThickness.values.byName(value)),
    code: (_, value) => {'thickness': 'FrostedGlassThickness.$value'},
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 4,
    to: 16,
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
    id: 'edge',
    name: 'Edge light',
    note: 'Clearest in dark mode',
    // Under it a tick box has no ring in dark mode.
    from: 50,
    to: 250,
    step: 10,
    unit: '%',
    read: (theme) => theme.rim.strength * 100,
    set: (theme, value) =>
        theme.copyWith(rim: theme.rim.copyWith(strength: value / 100)),
    code: (_, value) => {'rim.strength': shortNumber(value / 100)},
  ),
], compact: 'FrostedDensity.compact');

RawCornerScale _corners(FrostedThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 8),
    small: RawBand(0, 16),
    medium: RawBand(0, 19),
    large: RawBand(0, 28),
    extraLarge: RawBand(0, 34),
  ),
);
