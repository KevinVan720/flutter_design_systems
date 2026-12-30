import 'package:flutter/widgets.dart';

import '../book_marks.dart';
import '../chrome_metrics.dart';

/// Paints the dots between a name and its value.
class LedgerLeaderPainter extends CustomPainter {
  /// Paints [leader] in [color].
  const LedgerLeaderPainter(this.color, [this.leader = LedgerLeader.dots]);

  /// The colour of the dots.
  final Color color;

  /// What is drawn.
  final LedgerLeader leader;

  @override
  void paint(Canvas canvas, Size size) {
    if (leader != LedgerLeader.dots) {
      leader.paint(canvas, size, color);
      return;
    }
    const c = LedgerChromeMetrics.leaderCentre;
    const fade = LedgerChromeMetrics.leaderFade;
    final clear = color.withValues(alpha: 0);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (
      var x = c;
      x - fade < size.width;
      x += LedgerChromeMetrics.leaderPitch
    ) {
      final centre = Offset(x, c);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color, clear],
          stops: const [0, LedgerChromeMetrics.leaderDot / fade, 1],
        ).createShader(Rect.fromCircle(center: centre, radius: fade));
      canvas.drawCircle(centre, fade, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(LedgerLeaderPainter old) =>
      old.color != color || old.leader != leader;
}
