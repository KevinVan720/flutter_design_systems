import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Paints a spinner's ring: turning at [phase], or filled up to [fraction].
class Fluent2RingPainter extends CustomPainter {
  /// A ring in [track] with an [arc].
  Fluent2RingPainter({
    required this.phase,
    required this.track,
    required this.arc,
    required this.stroke,
    this.fraction,
  });

  /// How far it has turned, 0 to 1.
  final double phase;

  /// The colour of the whole ring.
  final Color track;

  /// The colour of the arc.
  final Color arc;

  /// The line width.
  final double stroke;

  /// How much is done, 0 to 1; when null it turns instead.
  final double? fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
    final held = fraction;
    if (held != null) {
      if (held > 0) {
        canvas.drawArc(
          rect,
          -math.pi / 2,
          math.pi * 2 * held,
          false,
          paint..color = arc,
        );
      }
      return;
    }
    // The arc grows and shrinks as it turns, as Fluent's tail does.
    final sweep = math.pi * (0.35 + 0.4 * math.sin(phase * math.pi).abs());
    final start = phase * math.pi * 4 - math.pi / 2;
    canvas.drawArc(rect, start, sweep, false, paint..color = arc);
  }

  @override
  bool shouldRepaint(Fluent2RingPainter old) =>
      old.phase != phase ||
      old.track != track ||
      old.arc != arc ||
      old.stroke != stroke ||
      old.fraction != fraction;
}
