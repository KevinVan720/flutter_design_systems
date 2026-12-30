// The drawing helpers parts share. Angles are degrees, counter-clockwise from +x with y up, as on a dial.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The point at the radius [r] and the angle [a], in degrees, around ([cx],
/// [cy]).
Offset comicPolar(double cx, double cy, double r, double a) {
  final t = a * math.pi / 180;
  return Offset(cx + r * math.cos(t), cy - r * math.sin(t));
}

/// A path through [pts], which is closed when [close] is true.
Path comicPolyPath(Iterable<Offset> pts, {bool close = true}) {
  final p = Path();
  var first = true;
  for (final o in pts) {
    first ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    first = false;
  }
  if (close) p.close();
  return p;
}

/// A paint for lines of the width [width].
Paint comicStrokePaint(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..color = color;

/// A paint for areas.
Paint comicFillPaint(Color color) => Paint()
  ..style = PaintingStyle.fill
  ..color = color;

/// Random numbers that are the same each time the app runs.
class ComicRand {
  /// Creates a [ComicRand].
  ComicRand(int seed) : _s = (seed * 2654435761 + 12345) & 0x7FFFFFFF;
  int _s;

  /// The next number, from 0 to 1.
  double next() {
    _s = (_s * 1103515245 + 12345) & 0x7FFFFFFF;
    return _s / 0x7FFFFFFF;
  }

  /// The next number between [a] and [b].
  double range(double a, double b) => a + (b - a) * next();
}

/// The points of a jagged star in a box of [w] by [h].
List<Offset> comicBurstPoints(
  double w,
  double h, {
  int spikes = 14,
  int seed = 3,
  double inner = .72,
  double jitter = .09,
  double pad = 4,
}) {
  final r = ComicRand(seed);
  final cx = w / 2, cy = h / 2, rx = w / 2 - pad, ry = h / 2 - pad;
  return [
    for (var i = 0; i < 2 * spikes; i++)
      () {
        final a = -math.pi / 2 + math.pi * i / spikes + r.range(-.05, .05);
        final f = i.isEven
            ? 1 - r.range(0, jitter)
            : inner + r.range(-jitter, jitter) * .6;
        return Offset(cx + rx * f * math.cos(a), cy + ry * f * math.sin(a));
      }(),
  ];
}
