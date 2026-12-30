import 'package:flutter/rendering.dart';

/// The check box's tick, [t] of its length drawn, in a box [s] wide. Not
/// exported.
Path hologramTickPath(double s, double t) {
  final a = Offset(s * 0.27, s * 0.52);
  final b = Offset(s * 0.43, s * 0.68);
  final e = Offset(s * 0.74, s * 0.34);
  final first = (a - b).distance;
  final second = (e - b).distance;
  final along = (first + second) * t;
  final path = Path()..moveTo(a.dx, a.dy);
  if (along <= first) {
    final p = Offset.lerp(a, b, along / first)!;
    path.lineTo(p.dx, p.dy);
  } else {
    final p = Offset.lerp(b, e, (along - first) / second)!;
    path
      ..lineTo(b.dx, b.dy)
      ..lineTo(p.dx, p.dy);
  }
  return path;
}

/// The tick's and the dash's stroke in a box [s] wide. Not exported.
Paint hologramTickPaint(double s, Color color) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = s * 0.1 + 0.4
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
