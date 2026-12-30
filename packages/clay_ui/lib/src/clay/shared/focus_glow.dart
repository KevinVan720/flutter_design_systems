import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'soft_shapes.dart';
import 'sprites.dart';

/// Draws the light for the keyboard focus, in [color] and as strong as [t], from 0 to 1. It is round the surface
/// [rect], or with [inside] along the inside of its edge.
void clayPaintFocusGlow(
  Canvas canvas,
  Rect rect,
  double radius,
  OutlinedBorder? outline,
  Color color,
  double t, {
  required bool inside,
  TextDirection? textDirection,
}) {
  if (t <= 0 || color.a <= 0 || rect.isEmpty) return;
  Path shapeAt(Rect box, double r) {
    if (outline != null) {
      return outline.getOuterPath(box, textDirection: textDirection);
    }
    final path = Path();
    clayAddShape(path, box, math.max(0, r));
    return path;
  }

  final short = rect.shortestSide;
  final face = shapeAt(rect, radius);
  canvas.save();
  if (inside && short < 32) {
    // A small well (a box, a ring): its wall is too narrow to glow along
    // without reading as a line, so its floor lights from the middle, the
    // light fading before it reaches the wall.
    canvas
      ..clipPath(face)
      ..drawRect(
        rect,
        Paint()
          ..isAntiAlias = true
          ..shader = RawRadialGradient(
            colors: [
              color.withValues(alpha: color.a * 0.8 * t),
              color.withValues(alpha: color.a * 0.5 * t),
              color.withValues(alpha: 0),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(rect),
      );
  } else if (inside) {
    final reach = math.min(6.0, short * 0.2);
    canvas.clipPath(face);
    paintInnerShadow(
      canvas,
      RRect.fromRectXY(rect, 0, 0),
      color: color.withValues(alpha: color.a * 0.75 * t),
      sigma: math.max(1.0, math.min(4.5, short * 0.14)),
      shape: ClayPartShape(
        math.max(0, radius - reach),
        given: outline,
        inset: reach,
      ),
      textDirection: textDirection,
    );
  } else {
    final dark = color.computeLuminance() < 0.3;
    // A light spreads wide and soft, a haze rather than a band; a dark glow
    // stays close, a shadow.
    final reach = dark ? 4.0 : 6.0;
    final box = rect.inflate(reach).shift(Offset(0, dark ? 2 * t : 0));
    // It has the face's corners as far out as it reaches, square ones round a
    // square face.
    final round = RawCornerBorder.maybeFrom(outline)
        ?.outset(EdgeInsets.all(reach));
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(24))
        ..addPath(face, Offset.zero),
    );
    paintSoftShadow(
      canvas,
      RRect.fromRectXY(box, 0, 0),
      color: color.withValues(alpha: color.a * (dark ? 0.95 : 0.75) * t),
      sigma: dark ? 3 : 5,
      shape: ClayPartShape(
        RawCornerBorder.outsetRadius(radius, reach),
        given: round ?? outline,
      ),
      textDirection: textDirection,
    );
  }
  canvas.restore();
}
