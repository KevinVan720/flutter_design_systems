import 'dart:ui' show Color;

import '../color.dart';

/// The colours a whole's parts take in turn, in a donut and in a meter of
/// several amounts: `primary`, `tertiary`, `secondary`, `outline`,
/// `inverseSurface`.
List<Color> expressivePartColors(ExpressiveColorScheme colors) => [
  colors.primary,
  colors.tertiary,
  colors.secondary,
  colors.outline,
  colors.inverseSurface,
];
