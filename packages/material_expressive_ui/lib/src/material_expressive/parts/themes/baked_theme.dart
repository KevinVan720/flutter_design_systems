/// A theme as it is stored in the package.
library;

import 'package:flutter/foundation.dart' show immutable;

import '../color/baked_colors.dart';
import '../motion/baked_motion.dart';
import '../shape/baked_shapes.dart';
import '../type/baked_type_scale.dart';

export '../color/baked_colors.dart';
export '../motion/baked_motion.dart';
export '../shape/baked_shapes.dart';
export '../type/baked_type_scale.dart';

/// The values of a theme.
@immutable
class ExpressiveBakedTheme {
  /// The values of a theme.
  const ExpressiveBakedTheme({
    required this.id,
    required this.seed,
    required this.variant,
    required this.contrast,
    required this.expression,
    required this.source,
    required this.colors,
    required this.type,
    required this.shapes,
    required this.motion,
  });

  /// The name of the theme.
  final String id;

  /// The colour that the others are made from.
  final int seed;

  /// How the colours are made: `tonalSpot`, `neutral`, `vibrant` or
  /// `expressive`.
  final String variant;

  /// The contrast: 0, 0.5 or 1.
  final double contrast;

  /// How lively it is: `calm`, `balanced` or `bold`.
  final String expression;

  /// Where the colours come from; null when they are made from [seed].
  final String? source;

  /// The colours in light and dark mode.
  final ExpressiveBakedColors colors;

  /// The text styles.
  final ExpressiveBakedTextTheme type;

  /// The corners.
  final ExpressiveBakedShapes shapes;

  /// The motion.
  final ExpressiveBakedMotion motion;
}
