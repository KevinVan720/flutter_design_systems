import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'face.dart';
import 'outline.dart';
import 'soft.dart';

/// The shadow of a piece with [outline]: as deep as [lift] says, [strength]
/// times as strong. A piece that is [edged] has no dark line at its foot. Not
/// exported.
void onePaintShadow(
  Canvas canvas,
  OneOutline outline,
  OneLift lift, {
  required double strength,
  required bool isDark,
  bool edged = false,
}) {
  final high = lift == OneLift.high;
  final slight = lift == OneLift.slight;
  final (a, down, soft) = slight
      ? (isDark ? 0.3 : 0.055, 1.5, 2.5)
      : high
      ? (isDark ? 0.4 : 0.14, 8.0, 14.0)
      : isDark
      ? (0.4, 6.0, 9.0)
      : (0.09, 5.0, 8.0);
  double dark(double share) => math.min(share * strength, 1);
  onePaintShades(canvas, outline, [
    (dark: dark(a), down: down, soft: soft),
    if (!isDark && !edged)
      (
        dark: dark(high ? 0.3 : (slight ? 0.09 : 0.16)),
        down: slight ? 0.4 : 0,
        soft: 0.5,
      ),
  ]);
}
