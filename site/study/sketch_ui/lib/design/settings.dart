import 'package:sketch_ui/sketch_ui.dart';
import 'package:stint_core/stint_core.dart'
    show
        LookChoice,
        LookSettings,
        LookSlider,
        cornersAt,
        cornersCode,
        shortNumber;
import 'package:ui_core/ui_core.dart' show RawCorner, RawCornerScale;

/// What the documentation lets a reader change in Sketch. A share of the
/// look's own reads in per cent: 100 % is Sketch as it ships.
final siteSettings = LookSettings<SketchThemeData>([
  LookSlider(
    id: 'wobble',
    name: 'Line wobble',
    from: 0,
    to: 200,
    step: 10,
    unit: '%',
    read: (theme) => theme.effects.wobble * 100,
    set: (theme, value) =>
        theme.copyWith(effects: theme.effects.copyWith(wobble: value / 100)),
    code: (_, value) => {'effects.wobble': shortNumber(value / 100)},
  ),
  LookSlider(
    id: 'curve',
    name: 'Line curve',
    from: 0,
    // Further, a tall panel's side bends into its words.
    to: 100,
    step: 10,
    unit: '%',
    read: (theme) => theme.effects.bowing * 100,
    set: (theme, value) =>
        theme.copyWith(effects: theme.effects.copyWith(bowing: value / 100)),
    code: (_, value) => {'effects.bowing': shortNumber(value / 100)},
  ),
  LookSlider(
    id: 'line',
    name: 'Line thickness',
    from: 60,
    to: 200,
    step: 10,
    unit: '%',
    read: (theme) => theme.pen.weight * 100,
    set: (theme, value) =>
        theme.copyWith(pen: theme.pen.copyWith(weight: value / 100)),
    code: (_, value) => {'pen.weight': shortNumber(value / 100)},
  ),
  LookChoice(
    id: 'pattern',
    name: 'Pattern',
    where: 'On progress bars, switches and tags',
    options: const {
      'lines': 'Lines',
      'crossed': 'Crossed',
      'dots': 'Dots',
      'dashes': 'Dashes',
      'zigzag': 'Zigzag',
      'flat': 'Flat',
    },
    read: (theme) => _patterns.entries
        .firstWhere((entry) => entry.value == theme.effects.hatch.pattern)
        .key,
    set: (theme, value) => theme.copyWith(
      effects: theme.effects.copyWith(
        hatch: theme.effects.hatch.copyWith(pattern: _patterns[value]),
      ),
    ),
    code: (_, value) => {'effects.hatch.pattern': '${_patterns[value]}'},
  ),
  LookSlider(
    id: 'hatch',
    name: 'Hatching',
    from: 60,
    to: 300,
    step: 20,
    unit: '%',
    first: 'Close',
    last: 'Wide',
    goneWith: ('pattern', 'flat'),
    read: (theme) => theme.effects.hatch.spacing * 100,
    set: (theme, value) => theme.copyWith(
      effects: theme.effects.copyWith(
        hatch: theme.effects.hatch.copyWith(spacing: value / 100),
      ),
    ),
    code: (_, value) => {'effects.hatch.spacing': shortNumber(value / 100)},
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 0,
    to: 14,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapes.corners.medium,
    set: (theme, value) => theme.copyWith(
      shapes: theme.shapes.copyWith(corners: _corners(theme, value)),
    ),
    code: (theme, value) =>
        cornersCode('shapes.corners', _corners(theme, value)),
  ),
], compact: 'SketchDensity.compact');

RawCornerScale _corners(SketchThemeData theme, double value) => cornersAt(
  theme.shapes.corners,
  value,
  step: RawCorner.medium,
  ranges: SketchShapes.shapeRanges,
);

const _patterns = {
  'lines': SketchHatchPattern.hachure,
  'crossed': SketchHatchPattern.crossHatch,
  'dots': SketchHatchPattern.dots,
  'dashes': SketchHatchPattern.dashed,
  'zigzag': SketchHatchPattern.zigzag,
  'flat': SketchHatchPattern.solid,
};
