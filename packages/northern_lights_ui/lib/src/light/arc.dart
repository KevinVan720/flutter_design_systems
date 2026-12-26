import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'lights.dart';

/// Lights the end of the arc that runs from [start] over [length] on [ring]:
/// amber foremost, the other colours behind it, out into the grey. Not
/// exported.
void auroraPaintArcLight(
  Canvas canvas,
  Rect ring, {
  required double start,
  required double length,
  required double width,
  required AuroraLights lights,
  required double strength,
}) {
  if (strength <= 0 || length == 0) return;
  if (length < 0) {
    // The other way round, as from right to left.
    canvas
      ..save()
      ..translate(2 * ring.center.dx, 0)
      ..scale(-1, 1);
    auroraPaintArcLight(
      canvas,
      ring,
      start: math.pi - start,
      length: -length,
      width: width,
      lights: lights,
      strength: strength,
    );
    canvas.restore();
    return;
  }
  final radius = ring.width / 2;
  final cap = width / radius;
  final tail = math.min(length + cap, 110 / radius);
  final set = [
    lights.green,
    lights.teal,
    lights.sky,
    lights.violet,
    lights.magenta,
    lights.rose,
    lights.amber,
  ];
  canvas.drawArc(
    ring,
    start,
    length,
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..shader = SweepGradient(
        colors: [
          set.first.withValues(alpha: 0),
          set.first.withValues(alpha: 0),
          for (final (i, color) in set.indexed)
            color.withValues(alpha: strength * math.min(1, 0.25 + 0.2 * i)),
        ],
        stops: [
          0,
          1 - tail / (2 * math.pi),
          for (var i = 0; i < set.length; i++)
            1 - tail / (2 * math.pi) * (1 - (i + 1) / set.length * 0.98),
        ],
        transform: GradientRotation(start + length + cap),
      ).createShader(ring),
  );
}
