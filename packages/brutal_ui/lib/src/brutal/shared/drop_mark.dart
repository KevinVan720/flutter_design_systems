/// The triangle at the end of a field that opens a list.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawReduceMotionOf;

/// A triangle, 12 by 8, that points down, or up while the list is [open].
class BrutalDropMark extends StatelessWidget {
  /// A triangle in this [color].
  const BrutalDropMark({super.key, required this.color, this.open = false});

  /// Whether the list is open.
  final bool open;

  /// The colour.
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: open ? 0.5 : 0),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 140),
    builder: (context, turns, _) => Transform.rotate(
      angle: turns * 6.283185307179586,
      child: CustomPaint(
        size: const Size(12, 8),
        painter: _TrianglePainter(color),
      ),
    ),
  );
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(size.width, 0)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}
