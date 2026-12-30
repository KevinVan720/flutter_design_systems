import 'dart:ui' show Color;

import '../color.dart';

/// The colours for a donut chart or a meter, in their order.
List<Color> expressivePartColors(ExpressiveColorScheme colors) => [
  colors.primary,
  colors.tertiary,
  colors.secondary,
  colors.outline,
  colors.inverseSurface,
];
