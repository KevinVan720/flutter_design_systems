// A switch on the plate with no cap on it.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Draws the switch of a keyboard without its key: a hole with a cross in it.
class KeycapSwitchPainter extends CustomPainter {
  /// A switch in the middle of the space.
  const KeycapSwitchPainter({
    required this.hole,
    required this.stem,
    this.radius = 4,
  });

  /// The colour of the hole.
  final Color hole;

  /// The colour of the cross.
  final Color stem;

  /// The corner radius of the hole.
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.shortestSide * .62, 34.0);
    if (side <= 0) return;
    final box = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: side,
      height: side,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, Radius.circular(radius)),
      Paint()..color = hole,
    );
    final arm = side * .26;
    final thick = math.max(3.0, side * .13);
    final paint = Paint()..color = stem;
    for (final (w, h) in [(2 * arm, thick), (thick, 2 * arm)]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: box.center, width: w, height: h),
          const Radius.circular(1),
        ),
        paint,
      );
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(KeycapSwitchPainter old) =>
      old.hole != hole || old.stem != stem || old.radius != radius;
}
