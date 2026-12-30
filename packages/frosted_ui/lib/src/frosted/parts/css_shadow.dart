import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A shadow with the values of a CSS `box-shadow`, whose blur Flutter counts
/// differently. For Frosted's own components.
BoxShadow frostedShadow({
  required Color color,
  double x = 0,
  double y = 0,
  double blur = 0,
  double spread = 0,
}) => BoxShadow(
  offset: Offset(x, y),
  blurRadius: blur <= 0 ? 0 : math.max(0, (blur / 2 - 0.5) / 0.57735),
  spreadRadius: spread,
  color: color,
);

/// The sigma of a CSS blur.
double frostedSigma(double blur) => blur / 2;
