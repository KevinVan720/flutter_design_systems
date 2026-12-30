import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Paints a dashed border in a box.
class LedgerDashedOutline extends CustomPainter {
  /// A dashed border in [color].
  const LedgerDashedOutline({
    required this.radius,
    required this.color,
    this.dash = 3,
    this.gap = 2,
  });

  /// The corners of the box.
  final BorderRadius radius;

  /// The colour of the dashes.
  final Color color;

  /// The length of a dash.
  final double dash;

  /// The gap between two dashes; it is changed a little so that they come out
  /// even.
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final box = radius.toRRect(Offset.zero & size).deflate(0.5);
    final path = Path()..addRRect(box);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    for (final metric in path.computeMetrics()) {
      // As many dashes as leave the gap nearest [gap], spaced evenly.
      final n = math.max(1, (metric.length / (dash + gap)).round());
      final step = metric.length / n;
      for (var i = 0; i < n; i++) {
        canvas.drawPath(metric.extractPath(i * step, i * step + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(LedgerDashedOutline old) =>
      old.radius != radius || old.color != color;
}
