/// A dashed outline, for a place where something can be put, such as a file or a card.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../pencil.dart';
import '../theme.dart';

/// Draws a dashed box or, with [round], a dashed circle.
class SketchDashedBox extends CustomPainter {
  /// A dashed box in [color].
  const SketchDashedBox({
    required this.color,
    required this.stroke,
    required this.roughness,
    this.fill,
    this.seed = 0x6473,
    this.round = false,
    this.radii = BorderRadius.zero,
  });

  /// The colour of the line.
  final Color color;

  /// The width of the line.
  final double stroke;

  /// How much the line wobbles. Use [SketchEffects.line] of the theme.
  final double roughness;

  /// The background colour; null for none.
  final Color? fill;

  /// The number that decides how the line wobbles; the same number draws the same line.
  final int seed;

  /// Whether it is a circle.
  final bool round;

  /// The radius of each corner.
  final BorderRadiusGeometry radii;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke);
    if (rect.isEmpty) return;
    final wobble =
        math.min(
          SketchMetrics.maxWobble,
          SketchMetrics.wobbleShare * rect.shortestSide,
        ) *
        roughness;
    final corners = radii.resolve(TextDirection.ltr);
    var outline = Path();
    if (round) {
      outline = SketchPencil.circle(seed, rect, wobble: wobble, overlap: 0);
    } else if (corners != BorderRadius.zero) {
      SketchPencil.loop(
        seed,
        corners.toRRect(rect).scaleRadii(),
        wobble: wobble,
        over: 0,
        fill: outline,
      );
    } else {
      SketchPencil.box(seed, rect, wobble: wobble, overshoot: 0, fill: outline);
    }
    if (fill case final paper?) {
      SketchPencil.paper(canvas, outline, paper);
    }
    SketchPencil.ink(
      canvas,
      outline,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
      dash: (7, 5),
    );
  }

  @override
  bool shouldRepaint(SketchDashedBox old) =>
      old.color != color ||
      old.stroke != stroke ||
      old.roughness != roughness ||
      old.fill != fill ||
      old.seed != seed ||
      old.round != round ||
      old.radii != radii;
}
