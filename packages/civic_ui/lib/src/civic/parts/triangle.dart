import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'spring.dart';
import '../theme.dart';

/// A small triangle that turns down when something opens.
class CivicTriangle extends StatelessWidget {
  /// A triangle in [color].
  const CivicTriangle({super.key, required this.isOpen, required this.color});

  /// Whether it points down.
  final bool isOpen;

  /// The colour.
  final Color color;

  /// The size.
  static const double size = 12;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return CivicSpringValue(
      value: isOpen ? 1 : 0,
      role: CivicMotionRole.state,
      builder: (context, turn, _) => Transform.rotate(
        angle: (rtl ? -1 : 1) * turn * math.pi / 2,
        child: CustomPaint(
          size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
          painter: _Triangle(color: color, rtl: rtl),
        ),
      ),
    );
  }
}

class _Triangle extends CustomPainter {
  const _Triangle({required this.color, required this.rtl});

  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = rtl
        ? (Path()
            ..moveTo(w, 0)
            ..lineTo(0, h / 2)
            ..lineTo(w, h))
        : (Path()
            ..moveTo(0, 0)
            ..lineTo(w, h / 2)
            ..lineTo(0, h));
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Triangle old) => old.color != color || old.rtl != rtl;
}
