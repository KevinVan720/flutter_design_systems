/// Paints the light and dark edges of a square box.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes.dart';

/// Whether [shape] has square corners.
bool retroDesktopIsBox(OutlinedBorder shape) =>
    shape is RetroDesktopBorder &&
    shape.cut == 0 &&
    (shape.cuts == BorderRadius.zero ||
        shape.cuts == BorderRadiusDirectional.zero);

/// Paints one light and one dark edge between [outer] and [inner].
void retroDesktopBoxStep(
  Canvas canvas,
  Rect outer,
  Rect inner, {
  required bool litFromRight,
  required Color light,
  required Color shade,
}) {
  if (outer.isEmpty) return;
  // Where the band closes over the box (a box thinner than its two sides),
  // the light's sides come first.
  final top = math.min(inner.top, outer.bottom);
  final foot = math.max(inner.bottom, top);
  final lit = Paint()..color = light, dark = Paint()..color = shade;
  void box(double left, double top, double right, double bottom, Paint paint) {
    if (left < right && top < bottom) {
      canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), paint);
    }
  }

  box(outer.left, outer.top, outer.right, top, lit);
  if (litFromRight) {
    final from = math.max(inner.right, outer.left);
    final far = math.min(inner.left, from);
    box(from, top, outer.right, outer.bottom, lit);
    box(outer.left, foot, from, outer.bottom, dark);
    box(outer.left, top, far, foot, dark);
  } else {
    final from = math.min(inner.left, outer.right);
    final far = math.max(inner.right, from);
    box(outer.left, top, from, outer.bottom, lit);
    box(from, foot, outer.right, outer.bottom, dark);
    box(far, top, outer.right, foot, dark);
  }
}
