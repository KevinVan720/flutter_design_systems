import 'package:clay_ui/clay_ui.dart';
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

/// What the documentation lets a reader change in Claymorphism. A share of the
/// look's own reads in per cent: 100 % is Claymorphism as it ships.
final siteSettings = LookSettings<ClayThemeData>([
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 4,
    to: 14,
    step: 1,
    unit: ' px',
    // A style's own may lie between two halves.
    read: (theme) => (theme.shapeScheme.corners.small * 2).roundToDouble() / 2,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
    code: (theme, value) =>
        cornersCode('shapeScheme.corners', _corners(theme, value)),
  ),
  LookSlider(
    id: 'puff',
    name: 'Puffiness',
    from: 30,
    to: 180,
    step: 10,
    unit: '%',
    read: (theme) => (theme.shapeScheme.depth ?? 1) * 100,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(depth: value / 100),
    ),
    code: (_, value) => {'shapeScheme.depth': shortNumber(value / 100)},
  ),
  LookSlider(
    id: 'shadow',
    name: 'Shadow',
    from: 30,
    to: 170,
    step: 10,
    unit: '%',
    read: (theme) => theme.relief.shadow * 100,
    set: (theme, value) =>
        theme.copyWith(relief: theme.relief.copyWith(shadow: value / 100)),
    code: (_, value) => {'relief.shadow': shortNumber(value / 100)},
  ),
  LookSlider(
    id: 'outline',
    name: 'Outline',
    from: 0,
    to: 1.5,
    step: .5,
    unit: ' px',
    first: 'None',
    read: (theme) => theme.edge.width,
    set: (theme, value) => theme.copyWith(
      edge: value == 0
          ? BorderSide.none
          : theme.edge.width > 0
          ? theme.edge.copyWith(width: value)
          : BorderSide(color: theme.colors.text, width: value),
    ),
    code: (theme, value) => {
      'edge': value == 0
          ? 'BorderSide.none'
          : theme.edge.width > 0
          ? 'theme.edge.copyWith(width: ${shortNumber(value)})'
          : 'BorderSide(color: theme.colors.text, width: ${shortNumber(value)})',
    },
  ),
  LookChoice(
    id: 'finish',
    name: 'Finish',
    options: const {'matte': 'Matte', 'gloss': 'Shiny'},
    read: _finish,
    set: (theme, value) =>
        value == _finish(theme) ? theme : theme.copyWith(sheen: _sheens[value]),
    code: (_, value) => {'sheen': 'ClaySheen.$value'},
  ),
], compact: 'ClayDensity.compact');

const _sheens = {'matte': ClaySheen.matte, 'gloss': ClaySheen.gloss};

/// Between satin and gloss the eye finds no difference.
String _finish(ClayThemeData theme) =>
    theme.sheen.kind == ClaySheenKind.matte ? 'matte' : 'gloss';

RawCornerScale _corners(ClayThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 9),
    small: RawBand(0, 14),
    medium: RawBand(0, 24),
    large: RawBand(0, 36),
    extraLarge: RawBand(0, 48),
  ),
);
