import 'dart:math' as math;
import 'dart:typed_data';

import 'program.dart';

// Where the colours stand: the patches round an edge and the rays of a flare,
// as numbers for the program. Not exported.

double _hash(double n) {
  final x = math.sin(n * 127.1 + 11.7) * 43758.5453;
  return x - x.floorToDouble();
}

/// Writes the colour between [i] and the next one, [t] radians along.
void _tint(Float32List out, int at, Float64List set, int i, double t) {
  final a = (i % 8) * 3;
  final b = ((i + 1) % 8) * 3;
  final m = 0.5 - 0.5 * math.cos(t);
  for (var c = 0; c < 3; c++) {
    out[at + c] = set[a + c] + (set[b + c] - set[a + c]) * m;
  }
}

// The colours round an edge, in an order that keeps neighbours apart.
const List<int> _round = [5, 1, 0, 2, 3, 4, 6, 7];

/// Sets [n]'s patches for a box [w] by [h] with corners of [r]: five to
/// fourteen, unevenly placed and unequally strong, so that dark stands
/// between them.
void auroraPatches(
  AuroraNumbers n,
  double w,
  double h,
  double r,
  double seed,
  double phase,
  double reach,
  Float64List set,
) {
  final v = n.values;
  final length = 2 * (w + h) - (8 - 2 * math.pi) * r;
  final count = (length / 112).round().clamp(5, AuroraNumbers.patches);
  // Below 4 the bright line would go with the colour.
  final depth = math.max((math.min(w, h) * 0.34).clamp(9.0, 28.0) * reach, 4.0);
  final gap = length / count;
  for (var k = 0; k < count; k++) {
    final z = seed + k * 3.7;
    final at = AuroraNumbers.p + k * 4;
    final q = AuroraNumbers.q + k * 4;
    final across = _place(
      v,
      at,
      (k + 0.5 + (_hash(z) - 0.5) * 0.5) * gap,
      w,
      h,
      r,
    );
    v[at + 2] = across * gap * (0.22 + 0.24 * _hash(z + 1));
    v[at + 3] = depth * (0.72 + 0.55 * _hash(z + 2));
    _tint(
      v,
      q,
      set,
      _round[count % 8 == 1 && k == count - 1 ? 3 : k % 8],
      0.25 * math.sin(phase * 0.52 + k * 1.9) + 0.25,
    );
    v[q + 3] = 0.38 + 0.62 * _hash(z + 3);
  }
  n.edges = count;
}

/// Writes the point [s] along the edge, clockwise from the start of the top
/// side, from the middle of the box; 1 on a side that runs across, -1 on one
/// that runs up and down.
double _place(Float32List out, int at, double s, double w, double h, double r) {
  final cx = w / 2 - r;
  final cy = h / 2 - r;
  final qa = math.pi / 2 * r;
  var k = 0;
  while (k < 7) {
    final side = k.isOdd ? qa : (k % 4 == 0 ? 2 * cx : 2 * cy);
    if (s <= side) break;
    s -= side;
    k++;
  }
  final g = r > 0 ? s / r : 0.0;
  final sin = math.sin(g) * r;
  final cos = math.cos(g) * r;
  final early = g < 0.785;
  final (x, y, across) = switch (k) {
    0 => (-cx + s, -h / 2, true),
    1 => (cx + sin, -cy - cos, early),
    2 => (w / 2, -cy + s, false),
    3 => (cx + cos, cy + sin, !early),
    4 => (cx - s, h / 2, true),
    5 => (-cx - sin, cy + cos, early),
    6 => (-w / 2, cy - s, false),
    _ => (-cx - cos, -cy - sin, !early),
  };
  out[at] = x;
  out[at + 1] = y;
  return across ? 1 : -1;
}

typedef _Ray = (double at, double width, double height, double strength, int i);

// A flare's rays, over its half width.
const List<_Ray> _rays = [
  (-0.90, 0.17, 0.40, 0.40, 4),
  (-0.60, 0.16, 0.86, 0.55, 6),
  (-0.33, 0.15, 0.62, 0.80, 7),
  (0, 0.23, 1, 1, 1),
  (0.31, 0.15, 0.80, 0.85, 3),
  (0.59, 0.15, 1.05, 0.55, 5),
  (0.88, 0.17, 0.46, 0.42, 0),
];

// A small part has room for three.
const List<_Ray> _few = [
  (-0.78, 0.62, 0.8, 0.72, 0),
  (0, 0.60, 1, 1, 1),
  (0.78, 0.62, 0.8, 0.72, 2),
];

// A wide panel has two tall curtains behind its seven.
const List<_Ray> _tall = [
  (-0.44, 0.075, 1.75, 0.30, 7),
  (0.46, 0.085, 1.95, 0.30, 2),
];

/// Sets [n]'s rays for a flare [half] wide to each side of [cx] and [height]
/// high, [fold] of which moves with [phase].
void auroraRays(
  AuroraNumbers n,
  double cx,
  double half,
  double height,
  double seed,
  double phase,
  double fold,
  int shift,
  Float64List set,
) {
  final v = n.values;
  final t = phase;
  var i = 0;
  void ray(double x, double w, double h, int color, double turn, double a) {
    final at = AuroraNumbers.x + i * 4;
    final q = AuroraNumbers.y + i * 4;
    v[at] = x;
    v[at + 1] = w;
    v[at + 2] = math.max(4, h);
    _tint(v, q, set, color + shift, turn);
    v[q + 3] = a;
    i++;
  }

  if (half < 30) {
    for (final (o, w, h, a, c) in _few) {
      final k = i;
      ray(
        cx + half * (o + 0.10 * math.sin(t * 0.53 + k * 1.7 + seed)),
        half * w * (1 + 0.14 * math.sin(t * 0.71 + k * 2.1 + seed)),
        height * h * (1 + fold * math.sin(t * 0.63 + k * 1.33 + seed * 2)),
        c + seed.floor(),
        0.3 * math.sin(t * 0.52 + k * 1.4 + seed) + 0.3,
        a * 0.92,
      );
    }
    n.rays = i;
    return;
  }
  if (half > 200) {
    for (final (o, w, h, a, c) in _tall) {
      ray(
        cx + half * (o + 0.10 * math.sin(t * 0.31 + c + seed)),
        half * w * (1 + 0.25 * math.sin(t * 0.47 + c)),
        height * h * (1 + fold * math.sin(t * 0.39 + c)),
        c,
        0.3,
        a * (1 + 0.3 * math.sin(t * 0.6 + c)),
      );
    }
  }
  for (var k = 0; k < _rays.length; k++) {
    final (o, w, h, a, c) = _rays[k];
    ray(
      cx + half * (o + 0.05 * math.sin(t * 0.53 + k * 1.7 + seed)),
      math.max(
        3.5,
        half * w * (1 + 0.16 * math.sin(t * 0.71 + k * 2.1 + seed)),
      ),
      height * h * (1 + fold * math.sin(t * 0.63 + k * 1.33 + seed * 2)),
      c,
      0.3 * math.sin(t * 0.52 + k * 1.4) + 0.3,
      a * (1 + 0.14 * math.sin(t * 0.9 + k * 2.6)),
    );
  }
  n.rays = i;
}

// The colours a value draws behind it: how far back, how wide, how strong.
const List<(double, double, double, int)> _tail = [
  (8, 16, 1, 1),
  (30, 18, 0.95, 2),
  (56, 20, 0.8, 3),
  (86, 22, 0.62, 5),
  (118, 24, 0.42, 6),
  (150, 24, 0.22, 7),
];

/// Sets [n]'s rays for a bar [w] long whose colours follow its end: the end
/// is on the right, or on the left when [reversed].
void auroraTail(
  AuroraNumbers n,
  double w,
  double phase,
  Float64List set, {
  required bool reversed,
}) {
  final v = n.values;
  final k = math.min(1, 0.35 + w / 260);
  for (var i = 0; i < _tail.length; i++) {
    final (back, wide, a, c) = _tail[i];
    final at = AuroraNumbers.x + i * 4;
    final q = AuroraNumbers.y + i * 4;
    v[at] = (reversed ? -1 : 1) * (w / 2 - back * k);
    v[at + 1] = wide * k.toDouble();
    v[at + 2] = 900;
    _tint(v, q, set, c, 0.3 * math.sin(phase * 0.6 + i) + 0.3);
    v[q + 3] = a * 1.9;
  }
  n.rays = _tail.length;
}
