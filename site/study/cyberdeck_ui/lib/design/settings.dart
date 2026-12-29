import 'package:cyberdeck_ui/cyberdeck_ui.dart';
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

/// What the documentation lets a reader change in Cyberpunk.
final siteSettings = LookSettings<CyberdeckThemeData>([
  LookSlider(
    id: 'cut',
    name: 'Corner cut',
    from: 0,
    to: 15,
    step: 1,
    unit: ' px',
    first: 'None',
    read: (theme) => theme.shapeScheme.corners.medium,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
    code: (theme, value) =>
        cornersCode('shapeScheme.corners', _corners(theme, value)),
  ),
  LookChoice(
    id: 'cuts',
    name: 'Cut corners',
    goneWith: ('cut', '0'),
    options: const {'all': 'All', 'diagonal': 'Diagonal', 'single': 'One'},
    read: (theme) => theme.cuts.name,
    set: (theme, value) =>
        theme.copyWith(cuts: CyberdeckCuts.values.byName(value)),
    code: (_, value) => {'cuts': 'CyberdeckCuts.$value'},
  ),
  LookChoice(
    id: 'line',
    name: 'Outline',
    options: const {
      'solid': 'Solid',
      'dashed': 'Dashed',
      'doubled': 'Double',
      'brackets': 'Corners',
      'rail': 'Rail',
      'glow': 'Glow',
    },
    read: (theme) => theme.lineStyle.name,
    set: (theme, value) =>
        theme.copyWith(lineStyle: CyberdeckLineStyle.values.byName(value)),
    code: (_, value) => {'lineStyle': 'CyberdeckLineStyle.$value'},
  ),
  LookSlider(
    id: 'width',
    name: 'Outline width',
    from: 1,
    to: 2.5,
    step: .5,
    unit: ' px',
    read: (theme) => theme.shapeScheme.stroke ?? 1,
    set: (theme, value) =>
        theme.copyWith(shapeScheme: theme.shapeScheme.copyWith(stroke: value)),
    code: (_, value) => {'shapeScheme.stroke': shortNumber(value)},
  ),
  LookChoice(
    id: 'decoration',
    name: 'Decoration',
    options: const {'full': 'Full', 'quiet': 'Quiet', 'plain': 'Plain'},
    read: _decoration,
    set: (theme, value) => value == _decoration(theme)
        ? theme
        : theme.copyWith(effects: _effects[value]),
    code: (_, value) => {'effects': 'CyberdeckEffects.$value'},
  ),
], compact: 'CyberdeckDensity.compact');

const _effects = {
  'full': CyberdeckEffects.full,
  'quiet': CyberdeckEffects.quiet,
  'plain': CyberdeckEffects.plain,
};

/// The nearest of [_effects].
String _decoration(CyberdeckThemeData theme) => theme.effects.frameBrackets
    ? 'full'
    : theme.effects.sectionIndices
    ? 'quiet'
    : 'plain';

RawCornerScale _corners(CyberdeckThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.medium,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 6),
    small: RawBand(0, 9),
    medium: RawBand(0, 15),
    large: RawBand(0, 24),
    extraLarge: RawBand(0, 27),
  ),
);
