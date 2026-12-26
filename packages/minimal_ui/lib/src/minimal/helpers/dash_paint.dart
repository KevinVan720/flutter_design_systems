/// The dashed frame of a place something can be dropped in.
library;

import 'package:flutter/widgets.dart';

import '../shapes.dart';

/// Paints [fill] in [shape] with a dashed edge: where files go
/// (a file upload's), or a card on a board.
class MinimalDashPainter extends CustomPainter {
  /// A dashed [shape].
  const MinimalDashPainter({
    required this.shape,
    required this.color,
    required this.fill,
    required this.width,
    required this.textDirection,
  });

  /// The outline.
  final OutlinedBorder shape;

  /// The dashes' colour.
  final Color color;

  /// What is inside them.
  final Color fill;

  /// How thick they are; 0 draws none.
  final double width;

  /// The reading direction, for a [shape] that has a start and an end.
  final TextDirection textDirection;

  static const double _dash = 5;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawPath(
      shape.getOuterPath(rect, textDirection: textDirection),
      Paint()..color = fill,
    );
    // The dash runs on its own centre line, concentric with the edge.
    final outline = MinimalShapes.inset(
      shape,
      width / 2,
    ).getOuterPath(rect.deflate(width / 2), textDirection: textDirection);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    // A rim of 0 draws no dashes.
    if (width <= 0) return;
    for (final metric in outline.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + _dash), paint);
        d += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(MinimalDashPainter old) =>
      old.shape != shape ||
      old.color != color ||
      old.fill != fill ||
      old.width != width ||
      old.textDirection != textDirection;
}
