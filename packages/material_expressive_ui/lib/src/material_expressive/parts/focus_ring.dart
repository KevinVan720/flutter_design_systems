/// Draws the focus ring.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../shape.dart';
import '../states.dart' show ExpressiveFocusRing;
import '../styling.dart';

/// Draws a focus ring around [shape], or inside its edge when [inward].
///
/// The [halo] is a second line that keeps the ring apart from what is around
/// it.
void expressivePaintFocusRing(
  Canvas canvas,
  Rect rect,
  OutlinedBorder shape, {
  required Color color,
  required double thickness,
  required double offset,
  TextDirection? textDirection,
  bool inward = false,
  Color? halo,
}) {
  if (inward) {
    final k = thickness / ExpressiveFocusRing.thickness;
    if (halo != null) {
      _strokeAround(
        canvas,
        rect,
        shape,
        out:
            -(expressiveInsetRingInnerInset +
                expressiveInsetRingInnerWidth / 2) *
            k,
        width: expressiveInsetRingInnerWidth * k,
        color: halo,
        textDirection: textDirection,
      );
    }
    _strokeAround(
      canvas,
      rect,
      shape,
      out: -expressiveInsetRingOuterWidth / 2 * k,
      width: expressiveInsetRingOuterWidth * k,
      color: color,
      textDirection: textDirection,
    );
    return;
  }
  _strokeAround(
    canvas,
    rect,
    shape,
    out: offset + thickness / 2,
    width: thickness,
    color: color,
    textDirection: textDirection,
  );
}

/// The width of the outer line of a ring inside the edge.
const double expressiveInsetRingOuterWidth = 2;

/// The distance from the edge to its inner line.
const double expressiveInsetRingInnerInset = 1;

/// The width of its inner line.
const double expressiveInsetRingInnerWidth = 3;

/// Draws a line around [shape] at a distance of [out].
void _strokeAround(
  Canvas canvas,
  Rect rect,
  OutlinedBorder shape, {
  required double out,
  required double width,
  required Color color,
  TextDirection? textDirection,
}) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color
    ..isAntiAlias = true;
  while (shape is ExpressiveContentBorder) {
    shape = shape.outline;
  }
  final corners = switch (shape) {
    ExpressiveCornerBorder() =>
      shape.radiiOn(rect, textDirection).toRRect(rect),
    RoundedRectangleBorder(:final borderRadius) =>
      borderRadius.resolve(textDirection).toRRect(rect).scaleRadii(),
    _ => null,
  };
  if (corners != null) {
    canvas.drawRRect(RawCornerBorder.outsetRRect(corners, out), paint);
    return;
  }
  canvas.drawPath(
    (RawCornerBorder.maybeFrom(shape)?.outset(EdgeInsets.all(out)) ?? shape)
        .getOuterPath(rect.inflate(out), textDirection: textDirection),
    paint,
  );
}
