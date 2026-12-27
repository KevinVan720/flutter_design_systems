/// A pencil line in dashes round a box: a place that waits for something, a file
/// or a card.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../pencil.dart';
import '../theme.dart';

/// Draws a box by hand in dashes that follow its wander; with [round] a circle.
class SketchDashedBox extends CustomPainter {
  /// A dashed box in [color].
  const SketchDashedBox({
    required this.color,
    required this.stroke,
    required this.roughness,
    this.fill,
    this.seed = 0x6473,
    this.round = false,
  });

  /// The dashes' colour.
  final Color color;

  /// Their width.
  final double stroke;

  /// How much the hand wanders, the theme's `SketchEffects.line`.
  final double roughness;

  /// The paper inside; null: none.
  final Color? fill;

  /// The seed it is drawn from.
  final int seed;

  /// Whether it is a circle.
  final bool round;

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
    var outline = Path();
    if (round) {
      outline = SketchPencil.circle(seed, rect, wobble: wobble, overlap: 0);
    } else {
      SketchPencil.box(seed, rect, wobble: wobble, overshoot: 0, fill: outline);
    }
    if (fill case final paper?) {
      canvas.drawPath(outline, Paint()..color = paper);
    }
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final dashes = Path();
    for (final metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 12) {
        dashes.addPath(
          metric.extractPath(d, math.min(d + 7, metric.length)),
          Offset.zero,
        );
      }
    }
    canvas.drawPath(dashes, pen);
  }

  @override
  bool shouldRepaint(SketchDashedBox old) =>
      old.color != color ||
      old.stroke != stroke ||
      old.roughness != roughness ||
      old.fill != fill ||
      old.seed != seed ||
      old.round != round;
}
