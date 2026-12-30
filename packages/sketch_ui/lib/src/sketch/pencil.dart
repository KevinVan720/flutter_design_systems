/// How Sketch draws lines, circles and boxes as if by hand.
library;

import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui show ImageFilter, VertexMode, Vertices;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'effects.dart';

import 'package:flutter/foundation.dart'
    show internal, kIsWeb, listEquals, visibleForTesting;

import 'pen.dart';
import 'shadow.dart';
import 'theme.dart';

/// A number for [key], always the same for the same text. Use it as the seed of
/// a drawing, so that its lines are the same each time.
///
/// ```dart
/// final seed = sketchSeed('Save');
/// ```
///
/// {@category Theme}
int sketchSeed(Object? key) {
  var h = 0x811C9DC5;
  for (final unit in '$key'.codeUnits) {
    h ^= unit;
    // h * 16777619, kept to 32 bits without leaving a double's integers.
    h = (h * 403 + ((h & 0xFF) << 24)) & 0xFFFFFFFF;
  }
  return h;
}

/// Random numbers from 0 to 1, always the same ones for the same seed.
///
/// {@category Theme}
class SketchRandom {
  /// Random numbers for [seed].
  SketchRandom(int seed)
    : _s = (seed & 0xFFFFFFFF) == 0 ? 7 : seed & 0xFFFFFFFF;

  int _s;

  /// The next number, from 0 to 1.
  double next() {
    var s = _s;
    s ^= (s << 13) & 0xFFFFFFFF;
    s ^= s >> 17;
    s ^= (s << 5) & 0xFFFFFFFF;
    _s = s;
    return (s % 1000003) / 1000003;
  }
}

// Paths the pencil has drawn, by what they were drawn from: a part that
// paints again (under a pointer, a press, a spring) draws the same lines
// without working them out again. The oldest go first past 1024.
final LinkedHashMap<Object, Object> _drawnPaths = LinkedHashMap();

T _cached<T extends Object>(Object key, T Function() draw) {
  final hit = _drawnPaths.remove(key);
  if (hit != null) return _drawnPaths[key] = hit as T;
  final made = draw();
  _drawnPaths[key] = made;
  if (_drawnPaths.length > 1024) _drawnPaths.remove(_drawnPaths.keys.first);
  return made;
}

// The points the strokes of a path go through, and those round a fill, by the
// path: [SketchPencil.ink] and [SketchPencil.paper] draw from them.
final Expando<List<List<Offset>>> _strokesOf = Expando();
final Expando<List<Offset>> _edgeOf = Expando();

// What was last laid of strokes or of an edge, by their points.
final Expando<_Mesh> _laidOf = Expando();

/// Paths for lines, circles and boxes that seem to be drawn by hand. The same
/// seed gives the same path.
///
/// {@category Theme}
abstract final class SketchPencil {
  /// The length from which a line wobbles along its way. A shorter one is only
  /// curved.
  static const double handLength = 56;

  /// Adds a line from [a] to [b] to [path]. It moves up to [wobble] off its way
  /// and runs up to [overshoot] past each end. A [wobble] of 0 draws it
  /// straight.
  ///
  /// [bow] curves the whole line by that much in its middle. With [hand] false,
  /// a long line is only curved, as a short one is.
  static void stroke(
    Path path,
    SketchRandom r,
    Offset a,
    Offset b,
    double wobble,
    double overshoot, {
    Path? through,
    bool opens = false,
    bool hand = true,
    bool inside = false,
    bool anchored = false,
    double bow = 0,
  }) {
    final d = b - a;
    final length = d.distance == 0 ? 1.0 : d.distance;
    final u = d / length;
    final n = Offset(-u.dy, u.dx);
    final o1 = (r.next() * 1.2 - 0.2) * overshoot;
    final o2 = (r.next() * 1.2 - 0.2) * overshoot;
    final s = a - u * o1;
    final e = b + u * o2;
    if (!hand || length < handLength || wobble <= 0) {
      // A short line bows and leans a little, enough to read as drawn at
      // its size; inside a box, toward the box's middle.
      final amp = math.min(wobble, 0.4 + length * 0.025);
      var a1 = (r.next() - 0.5) * 2 * amp;
      var a2 = (r.next() - 0.5) * 2 * amp;
      if (inside) {
        // Mostly inward; outward only a little, never past a clip's reach.
        a1 = a1 >= 0 ? a1 : a1 * 0.3;
        a2 = a2 >= 0 ? a2 : a2 * 0.3;
      }
      var c1 = a + d * 0.33 + n * a1;
      var c2 = a + d * 0.67 + n * a2;
      if (bow != 0) {
        // A cubic's handles this far out bow its middle by [bow].
        c1 += n * (bow / 0.75);
        c2 += n * (bow / 0.75);
      }
      path
        ..moveTo(s.dx, s.dy)
        ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, e.dx, e.dy);
      (_strokesOf[path] ??= []).add(_along(s, c1, c2, e));
      // The same bow from a to b without the run past them: the edge a fill
      // follows.
      if (through != null) {
        opens ? through.moveTo(a.dx, a.dy) : through.lineTo(a.dx, a.dy);
        through.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
        (_edgeOf[through] ??= []).addAll(_along(a, c1, c2, b));
      }
      return;
    }
    // A hand line is worked out once per stream, ends and wobble: a rule
    // painted again (a hover, a scroll, a spring) reuses it, and the stream
    // moves on as if it had been drawn.
    final (line, points, after) = _cached(
      ('stroke', r._s, a, b, wobble, o1, o2, inside, anchored, bow),
      () => _hand(
        r,
        a,
        b,
        wobble,
        s,
        e,
        o1,
        o2,
        length,
        u,
        n,
        inside,
        anchored,
        bow,
      ),
    );
    r._s = after;
    path.addPath(line, Offset.zero);
    (_strokesOf[path] ??= []).addAll(_strokesOf[line]!);
    if (through != null) {
      opens
          ? through.moveTo(points.first.dx, points.first.dy)
          : through.lineTo(points.first.dx, points.first.dy);
      _smoothOnto(through, points);
      (_edgeOf[through] ??= []).addAll(_dense(points));
    }
  }

  static (Path, List<Offset>, int) _hand(
    SketchRandom r,
    Offset a,
    Offset b,
    double wobble,
    Offset s,
    Offset e,
    double o1,
    double o2,
    double length,
    Offset u,
    Offset n,
    bool inside,
    bool anchored,
    double bow,
  ) {
    // The sway: one or two slow half-waves over the line; the waver: a finer
    // one; both measured from the start.
    final sway = 150 + r.next() * 170;
    final waver = 38 + r.next() * 30;
    final p1 = r.next() * 2 * math.pi;
    final p2 = r.next() * 2 * math.pi;
    final tilt0 = (r.next() - 0.5) * wobble * 0.5;
    final tilt1 = (r.next() - 0.5) * wobble * 0.5;
    double wander(double at) =>
        wobble *
        (0.38 * (math.sin(2 * math.pi * at / sway + p1) - math.sin(p1)) +
            0.12 * (math.sin(2 * math.pi * at / waver + p2) - math.sin(p2)));
    // Anchored (a rule that meets another at its end): both ends on the
    // ruler's line, the wander between them.
    final endWander = anchored ? wander(length) : 0.0;
    double raw(double at) => anchored
        ? wander(at) - endWander * (at / length)
        : tilt0 + (tilt1 - tilt0) * (at / length) + wander(at);
    // The bow over the whole line, its ends left where they stand.
    double arch(double at) => bow * math.sin(math.pi * at / length);
    final count = (length / 14).ceil();
    // Inside a box: the line wanders toward the box's middle, never out
    // past its edge, where a clip at the box would cut it flat.
    var lift = 0.0;
    if (inside && !anchored) {
      for (var k = 0; k <= count; k++) {
        lift = math.max(lift, -raw(length * k / count));
      }
    }
    double off(double at) {
      if (!(inside && anchored)) {
        return bow == 0 ? raw(at) + lift : raw(at) + lift + arch(at);
      }
      // Both: folded back inward (a soft fold, no corner), its ends still
      // on the ruler's line.
      final v = bow == 0 ? raw(at) : raw(at) + arch(at);
      return math.sqrt(v * v + 0.09) - 0.3;
    }

    final points = <Offset>[
      for (var k = 0; k <= count; k++)
        () {
          final at = length * k / count;
          return a + u * at + n * off(at);
        }(),
    ];
    final line = <Offset>[
      if (o1 != 0) s + n * off(0),
      ...points,
      if (o2 != 0) e + n * off(length),
    ];
    final path = _smooth(line);
    // Where the hand stops short of an end it swings past it and goes back over
    // the line: what is seen runs from the one furthest point to the other.
    final drawn = _dense(line);
    var first = 0, last = 0;
    double along(int i) => drawn[i].dx * u.dx + drawn[i].dy * u.dy;
    for (var i = 1; i < drawn.length; i++) {
      if (along(i) < along(first)) first = i;
      if (along(i) > along(last)) last = i;
    }
    _strokesOf[path] = [drawn.sublist(first, last + 1)];
    return (path, points, r._s);
  }

  /// A circle or an oval in [oval], as one line that runs a little past its
  /// start, by about [overlap] of a turn. It moves up to [wobble] off its way;
  /// 0 draws it exactly.
  ///
  /// [start] is the angle where it begins, in radians, clockwise from the
  /// right.
  static Path circle(
    int seed,
    Rect oval, {
    required double wobble,
    double overlap = 0.08,
    double? start,
  }) => _cached((
    'circle',
    seed,
    oval,
    wobble,
    overlap,
    start,
  ), () => _circle(seed, oval, wobble, overlap, start));

  static Path _circle(
    int seed,
    Rect oval,
    double wobble,
    double overlap,
    double? from,
  ) {
    if (wobble <= 0) {
      if (from == null) return Path()..addOval(oval);
      return Path()
        ..addArc(oval, from, math.pi)
        ..arcTo(oval, from + math.pi, math.pi, false);
    }
    final r = SketchRandom(seed);
    final c = oval.center;
    final rx = oval.width / 2;
    final ry = oval.height / 2;
    final pick = r.next() * 2 * math.pi;
    final start = from ?? pick;
    final turns = 1 + overlap * (0.6 + 0.8 * r.next());
    final sweep = 2 * math.pi * turns;
    // How far the end lands from the start, in or out: the stroke runs on
    // over its start and only then drifts off, so the two never part into a
    // doubled arc and its end never hooks.
    final miss = (r.next() < 0.5 ? -1 : 1) * wobble * (0.25 + 0.25 * r.next());
    // The hand's shape (an egg's lean and a three-lobed lump), the one the
    // circle's fill takes too.
    final (squash, phase, lobe, phase3) = _roundShape(seed, wobble);
    final count = math.max(14, (math.pi * (rx + ry) / 4).ceil());
    final steps = (count * sweep / (2 * math.pi)).ceil();
    final points = <Offset>[
      for (var k = 0; k <= steps; k++)
        () {
          final t = k / steps;
          final angle = start + sweep * t;
          final past = turns > 1
              ? math.max(0.0, t * turns - 1) / (turns - 1)
              : 0.0;
          final grow =
              miss * past * past +
              squash * math.sin(2 * angle + phase) +
              lobe * math.sin(3 * angle + phase3);
          return c +
              Offset(
                math.cos(angle) * (rx + grow),
                math.sin(angle) * (ry + grow),
              );
        }(),
    ];
    return _smooth(points);
  }

  // A hand circle's shape from [seed]: how far it leans to an egg and
  // where, and how far it lumps in three and where.
  static (double, double, double, double) _roundShape(int seed, double wobble) {
    final r = SketchRandom(seed ^ 0x726e6473);
    return (
      (r.next() - 0.5) * wobble * 0.9,
      r.next() * 2 * math.pi,
      (r.next() - 0.5) * wobble * 0.5,
      r.next() * 2 * math.pi,
    );
  }

  /// The surface inside the [circle] of the same [seed] and [oval], for its
  /// background colour.
  static Path disc(int seed, Rect oval, {required double wobble}) {
    if (wobble <= 0) return Path()..addOval(oval);
    return _cached(('disc', seed, oval, wobble), () {
      final r = SketchRandom(seed ^ 0x2c1b3c6d);
      final shift = Offset(
        (r.next() - 0.5) * wobble * 0.3,
        (r.next() - 0.5) * wobble * 0.3,
      );
      final shrink = wobble * 0.15 * r.next();
      final (squash, phase, lobe, phase3) = _roundShape(seed, wobble);
      final c = oval.center + shift;
      final rx = oval.width / 2 - shrink;
      final ry = oval.height / 2 - shrink;
      final count = math.max(16, (math.pi * (rx + ry) / 4).ceil());
      final points = <Offset>[
        for (var k = 0; k < count; k++)
          () {
            final angle = 2 * math.pi * k / count;
            final grow =
                squash * math.sin(2 * angle + phase) +
                lobe * math.sin(3 * angle + phase3);
            return c +
                Offset(
                  math.cos(angle) * (rx + grow),
                  math.sin(angle) * (ry + grow),
                );
          }(),
      ];
      final edge = _smoothClosed(points);
      _edgeOf[edge] = _dense([...points, points.first]);
      return edge;
    });
  }

  /// A box of four lines, each running up to [overshoot] past its corners.
  /// [fill] gets the closed outline, for a background colour. [bowing] is as
  /// [SketchEffects.bowing].
  static Path box(
    int seed,
    Rect rect, {
    required double wobble,
    required double overshoot,
    Path? fill,
    int? corners,
    double bowing = 0,
  }) {
    final (line, edge) = _cached((
      'box',
      seed,
      rect,
      wobble,
      overshoot,
      corners,
      bowing,
    ), () => _box(seed, rect, wobble, overshoot, corners ?? seed, bowing));
    if (fill != null) {
      fill.addPath(edge, Offset.zero);
      _edgeOf[fill] = _edgeOf[edge];
    }
    return line;
  }

  static (Path, Path) _box(
    int seed,
    Rect rect,
    double wobble,
    double overshoot,
    int corners,
    double bowing,
  ) {
    final fill = Path();
    final r = SketchRandom(seed);
    // The corners' jitter from a stream of their own: a second pass of the
    // same seed follows the first line's drift with corners of its own.
    final rc = SketchRandom(corners ^ 0x63726e72);
    double j() => (rc.next() - 0.5) * wobble * 0.6;
    // A long edge wanders more than its part's short side alone allows (a
    // thin bar's long sides would otherwise come out ruled), up to an eighth
    // of that side so the part keeps its shape.
    final short = rect.shortestSide;
    final full = SketchMetrics.wobbleShare * short;
    final rough = full > 0 ? math.min(1.0, wobble / full) : 0.0;
    double drift(double length) => math.max(
      wobble,
      math.min(
            math.min(SketchMetrics.maxWobble, 0.008 * length),
            0.12 * short,
          ) *
          rough,
    );
    final across = drift(rect.width);
    final down = drift(rect.height);
    // Each side's bow, its way picked by the seed: a hundredth of its length
    // at bowing 1.
    double bow(double length, int side) => bowing == 0
        ? 0
        : bowing * length * 0.01 * ((seed >> side) & 1 == 0 ? 1 : -1);
    final p = Path();
    final l = rect.left;
    final t = rect.top;
    final rt = rect.right;
    final b = rect.bottom;
    stroke(
      p,
      r,
      Offset(l + j(), t + j()),
      Offset(rt + j(), t + j()),
      across,
      overshoot,
      through: fill,
      inside: true,
      bow: bow(rect.width, 0),
      opens: true,
    );
    stroke(
      p,
      r,
      Offset(rt + j(), t + j()),
      Offset(rt + j(), b + j()),
      down,
      overshoot,
      through: fill,
      inside: true,
      bow: bow(rect.height, 1),
    );
    stroke(
      p,
      r,
      Offset(rt + j(), b + j()),
      Offset(l + j(), b + j()),
      across,
      overshoot,
      through: fill,
      inside: true,
      bow: bow(rect.width, 2),
    );
    stroke(
      p,
      r,
      Offset(l + j(), b + j()),
      Offset(l + j(), t + j()),
      down,
      overshoot,
      through: fill,
      inside: true,
      bow: bow(rect.height, 3),
    );
    fill.close();
    return (p, fill);
  }

  /// A line round the rounded box [shape] that runs a little past its start, by
  /// [over] of the way round. It moves up to half of [wobble] off its way.
  /// [fill] gets the closed outline, for a background colour. [bowing] is as
  /// [SketchEffects.bowing].
  static Path loop(
    int seed,
    RRect shape, {
    required double wobble,
    double over = 0.12,
    Path? fill,
    double bowing = 0,
  }) {
    final (line, edge) = _cached((
      'loop',
      seed,
      shape,
      wobble,
      over,
      bowing,
    ), () => _loop(seed, shape, wobble, over, bowing));
    if (fill != null) {
      fill.addPath(edge, Offset.zero);
      _edgeOf[fill] = _edgeOf[edge];
    }
    return line;
  }

  static (Path, Path) _loop(
    int seed,
    RRect shape,
    double wobble,
    double over,
    double bowing,
  ) {
    final r = SketchRandom(seed);
    final short = math.min(shape.width, shape.height);
    final long = math.max(shape.width, shape.height);
    // Long shapes get more points and a longer wave than their short side
    // alone allows (a pill's sides would otherwise come out ruled), up to a
    // tenth of that side so the shape holds.
    final n = math.max(28, (2 * (shape.width + shape.height) / 12).ceil());
    final full = SketchMetrics.wobbleShare * short;
    final rough = full > 0 ? math.min(1.0, wobble / full) : 0.0;
    final swing = math.max(
      wobble * 0.35,
      math.min(
            math.min(SketchMetrics.maxWobble * 0.6, 0.006 * long),
            0.1 * short,
          ) *
          rough,
    );
    final points = _perimeter(shape, n);
    // Each straight side's bow, its way picked by the seed: a hundredth of
    // its length at bowing 1, none round the corners.
    final bows = bowing == 0 ? null : _sideBows(seed, shape, n, bowing);
    final c = shape.center;
    final phase = r.next() * 2 * math.pi;
    final waves = 2 + (r.next() * 2).floor();
    for (var i = 0; i < n; i++) {
      final d = points[i] - c;
      final length = d.distance == 0 ? 1.0 : d.distance;
      final o =
          math.sin(i / n * 2 * math.pi * waves + phase) * swing +
          (r.next() - 0.5) * wobble * 0.3;
      points[i] = bows == null
          ? points[i] + d / length * o
          : points[i] + d / length * o + bows[i];
    }
    final fill = _smoothClosed(points);
    _edgeOf[fill] = _dense([...points, points.first]);
    final k = (r.next() * n).floor();
    final turned = [...points.sublist(k), ...points.sublist(0, k)];
    final extra = over <= 0
        ? 0
        : math.max(1, (n * over * (wobble < 1.2 ? 0.5 : 1)).round());
    for (var i = 0; i < extra; i++) {
      turned.add(
        turned[i] +
            Offset(
              (r.next() - 0.5) * wobble * 0.7,
              (r.next() - 0.5) * wobble * 0.7,
            ),
      );
    }
    // With no run past its start the line still closes.
    if (extra == 0) turned.add(turned.first);
    return (_smooth(turned), fill);
  }

  /// Lines at 45 degrees over [rect], [gap] apart. Clip the canvas to the
  /// surface first.
  static Path hatch(
    int seed,
    Rect rect, {
    double gap = 3.6,
    double wobble = 0.5,
  }) => _cached(('hatch', seed, rect, gap, wobble), () {
    final r = SketchRandom(seed);
    final p = Path();
    final h = rect.height;
    for (var t = -h; t < rect.width; t += gap) {
      stroke(
        p,
        r,
        Offset(rect.left + t + (r.next() - 0.5), rect.bottom),
        Offset(rect.left + t + h + (r.next() - 0.5), rect.top),
        wobble,
        0.4,
        hand: false,
      );
    }
    return p;
  });

  /// A zigzag line that fills [band], from its start in [direction].
  static Path zigzag(
    int seed,
    Rect band,
    TextDirection direction, {
    double pitch = 7,
  }) {
    final r = SketchRandom(seed);
    final p = Path();
    final count = math.max(2, (band.width / (pitch / 2)).round());
    for (var i = 0; i <= count; i++) {
      final end = i == 0 || i == count;
      final x = band.width * i / count + (end ? 0 : (r.next() - 0.5) * 1.2);
      final y = (i.isEven ? band.bottom : band.top) + (r.next() - 0.5) * 0.8;
      final at = Offset(
        direction == TextDirection.rtl ? band.right - x : band.left + x,
        y,
      );
      i == 0 ? p.moveTo(at.dx, at.dy) : p.lineTo(at.dx, at.dy);
    }
    return p;
  }

  /// The first part of [path], up to [t] of its length, from 0 to 1. Use it to
  /// animate a line that is being drawn.
  static Path drawn(Path path, double t) {
    if (t >= 1) return path;
    final out = Path();
    if (t <= 0) return out;
    final metrics = path.computeMetrics().toList();
    var left = metrics.fold<double>(0, (sum, m) => sum + m.length) * t;
    for (final m in metrics) {
      if (left <= 0) break;
      final take = math.min(m.length, left);
      out.addPath(m.extractPath(0, take), Offset.zero);
      left -= take;
    }
    return out;
  }

  /// A line round any [outline], such as the one of a `ShapeBorder`. It moves
  /// up to half of [wobble] off its way and runs a little past its start, by
  /// [over] of the way round. [fill] gets the closed outline, for a background
  /// colour.
  ///
  /// ```dart
  /// SketchPencil.trace(7, const StadiumBorder().getOuterPath(rect), wobble: 1.2)
  /// ```
  static Path trace(
    int seed,
    Path outline, {
    required double wobble,
    double over = 0.12,
    Path? fill,
    double bowing = 0,
  }) {
    final r = SketchRandom(seed);
    final line = Path();
    for (final metric in outline.computeMetrics()) {
      final length = metric.length;
      if (length <= 0) continue;
      final n = math.max(32, (length / 8).ceil());
      final phase = r.next() * 2 * math.pi;
      final waves = 2 + (r.next() * 2).floor();
      final points = <Offset>[];
      for (var i = 0; i < n; i++) {
        final at = metric.getTangentForOffset(length * i / n);
        if (at == null) continue;
        final across = Offset(-at.vector.dy, at.vector.dx);
        final o =
            math.sin(i / n * 2 * math.pi * waves + phase) * wobble * 0.35 +
            (r.next() - 0.5) * wobble * 0.3;
        points.add(
          at.position +
              across *
                  (bowing == 0
                      ? o
                      : o + _bulge(seed, i / n, bowing * length / 4)),
        );
      }
      if (points.length < 3) continue;
      if (!metric.isClosed) {
        line.addPath(_smooth(points), Offset.zero);
        (_strokesOf[line] ??= []).add(points);
        fill?.addPath(_smooth(points)..close(), Offset.zero);
        continue;
      }
      if (fill != null) {
        fill.addPath(_smoothClosed(points), Offset.zero);
        // Two edges are no fan.
        _edgeOf[fill] = _edgeOf[fill] == null && line.computeMetrics().isEmpty
            ? _dense([...points, points.first])
            : null;
      }
      final k = (r.next() * points.length).floor();
      final turned = [...points.sublist(k), ...points.sublist(0, k)];
      final extra = over <= 0 ? 0 : math.max(1, (points.length * over).round());
      for (var i = 0; i < extra; i++) {
        turned.add(
          turned[i % points.length] +
              Offset(
                (r.next() - 0.5) * wobble * 0.7,
                (r.next() - 0.5) * wobble * 0.7,
              ),
        );
      }
      if (extra == 0) turned.add(turned.first);
      line.addPath(_smooth(turned), Offset.zero);
      (_strokesOf[line] ??= []).add(turned);
    }
    return line;
  }

  // How far each of [n] points round [s] (as [_perimeter] places them) moves
  // across its side for [bowing]: along each straight side a half wave a
  // hundredth of the side deep at bowing 1, out or in as [seed] picks;
  // nothing on the corners.
  static List<Offset> _sideBows(int seed, RRect s, int n, double bowing) {
    final w = s.width;
    final h = s.height;
    double cap(double v) => math.max(0, math.min(v, math.min(w, h) / 2));
    final tl = cap(s.tlRadiusX);
    final tr = cap(s.trRadiusX);
    final br = cap(s.brRadiusX);
    final bl = cap(s.blRadiusX);
    // The outline's parts in [_perimeter]'s order: (length, side or -1).
    final parts = <(double, int)>[
      (w - tl - tr, 0),
      (math.pi * tr / 2, -1),
      (h - tr - br, 1),
      (math.pi * br / 2, -1),
      (w - br - bl, 2),
      (math.pi * bl / 2, -1),
      (h - bl - tl, 3),
      (math.pi * tl / 2, -1),
    ];
    // Each side's outward normal: top, right, bottom, left.
    const out = [Offset(0, -1), Offset(1, 0), Offset(0, 1), Offset(-1, 0)];
    final total = parts.fold<double>(0, (sum, p) => sum + p.$1);
    return [
      for (var i = 0; i < n; i++)
        () {
          var d = total * i / n;
          for (final (l, side) in parts) {
            if (d <= l) {
              if (side < 0 || l <= 0) return Offset.zero;
              final way = (seed >> side) & 1 == 0 ? 1.0 : -1.0;
              return out[side] *
                  (bowing * l * 0.01 * way * math.sin(math.pi * d / l));
            }
            d -= l;
          }
          return Offset.zero;
        }(),
    ];
  }

  // A closed line's bow at [share] of the way round: two slow swells and
  // two draws-in, a hundredth of [span] deep, turned by [seed].
  static double _bulge(int seed, double share, double span) =>
      span * 0.01 * math.sin(share * 4 * math.pi + (seed & 0xFF) / 40.0);

  // n points evenly along [s]'s outline, from the top edge's start.
  static List<Offset> _perimeter(RRect s, int n) {
    final w = s.width;
    final h = s.height;
    double cap(double v) => math.max(0, math.min(v, math.min(w, h) / 2));
    final tl = cap(s.tlRadiusX);
    final tr = cap(s.trRadiusX);
    final br = cap(s.brRadiusX);
    final bl = cap(s.blRadiusX);
    // Each part of the outline: a line (from, to) or a quarter arc
    // (centre, radius, start angle).
    final parts = <(double, Offset Function(double))>[];
    void line(Offset a, Offset b) {
      final l = (b - a).distance;
      parts.add((l, (d) => l == 0 ? a : a + (b - a) * (d / l)));
    }

    void arc(Offset c, double radius, double start) {
      final l = math.pi * radius / 2;
      parts.add((
        l,
        (d) {
          final a = start + (radius == 0 ? 0 : d / radius);
          return c + Offset(math.cos(a), math.sin(a)) * radius;
        },
      ));
    }

    line(Offset(s.left + tl, s.top), Offset(s.right - tr, s.top));
    arc(Offset(s.right - tr, s.top + tr), tr, -math.pi / 2);
    line(Offset(s.right, s.top + tr), Offset(s.right, s.bottom - br));
    arc(Offset(s.right - br, s.bottom - br), br, 0);
    line(Offset(s.right - br, s.bottom), Offset(s.left + bl, s.bottom));
    arc(Offset(s.left + bl, s.bottom - bl), bl, math.pi / 2);
    line(Offset(s.left, s.bottom - bl), Offset(s.left, s.top + tl));
    arc(Offset(s.left + tl, s.top + tl), tl, math.pi);
    final total = parts.fold<double>(0, (sum, p) => sum + p.$1);
    return [
      for (var i = 0; i < n; i++)
        () {
          var d = total * i / n;
          for (final (i, (l, at)) in parts.indexed) {
            if (d <= l || i == parts.length - 1) return at(math.min(d, l));
            d -= l;
          }
          return s.center;
        }(),
    ];
  }

  // A smooth closed line through [p] (Catmull-Rom as cubics).
  static Path _smoothClosed(List<Offset> p) {
    final n = p.length;
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    for (var i = 0; i < n; i++) {
      final p0 = p[(i - 1 + n) % n];
      final p1 = p[i];
      final p2 = p[(i + 1) % n];
      final p3 = p[(i + 2) % n];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path..close();
  }

  // A smooth line through [p] onto [path], from wherever it stands at p[0].
  static void _smoothOnto(Path path, List<Offset> p) {
    for (var i = 0; i < p.length - 1; i++) {
      final p0 = p[math.max(0, i - 1)];
      final p1 = p[i];
      final p2 = p[i + 1];
      final p3 = p[math.min(p.length - 1, i + 2)];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
  }

  // A smooth open line through [p] (Catmull-Rom as cubics).
  static Path _smooth(List<Offset> p) {
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    for (var i = 0; i < p.length - 1; i++) {
      final p0 = p[math.max(0, i - 1)];
      final p1 = p[i];
      final p2 = p[i + 1];
      final p3 = p[math.min(p.length - 1, i + 2)];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    _strokesOf[path] = [p];
    return path;
  }

  // Points along a cubic.
  static List<Offset> _along(Offset a, Offset c1, Offset c2, Offset b) => [
    for (var k = 0; k <= 8; k++) _at(a, c1, c2, b, k / 8),
  ];

  static Offset _at(Offset a, Offset c1, Offset c2, Offset b, double t) {
    final s = 1 - t;
    return a * (s * s * s) +
        c1 * (3 * s * s * t) +
        c2 * (3 * s * t * t) +
        b * (t * t * t);
  }

  // Points on the smooth line through [p], so near each other that straight
  // pieces between them stay within a tenth of a pixel of it.
  static List<Offset> _dense(List<Offset> p) {
    final out = [p.first];
    for (var i = 0; i < p.length - 1; i++) {
      final p0 = p[math.max(0, i - 1)];
      final p1 = p[i];
      final p2 = p[i + 1];
      final p3 = p[math.min(p.length - 1, i + 2)];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      final chord = p2 - p1;
      final bend =
          (c1 - p1 - chord / 3).distance + (p2 - c2 - chord / 3).distance;
      final pieces = math.sqrt(bend / 0.13).ceil().clamp(1, 12);
      for (var k = 1; k <= pieces; k++) {
        out.add(_at(p1, c1, c2, p2, k / pieces));
      }
    }
    return out;
  }

  /// Whether [ink] and [paper] draw triangles instead of a path, which is
  /// faster on the web.
  @internal
  @visibleForTesting
  static bool lays = kIsWeb;

  /// Draws [line], a path of this class, with [pen]; with [dash] in dashes of
  /// that length and distance. [crosses] is false if its strokes don't touch
  /// each other.
  @internal
  static void ink(
    Canvas canvas,
    Path line,
    Paint pen, {
    (double long, double apart)? dash,
    bool crosses = true,
  }) {
    final strokes = switch ((_strokesOf[line], _edgeOf[line])) {
      (final strokes?, _) => strokes,
      (_, final edge?) => [
        [...edge, edge.first],
      ],
      _ => null,
    };
    // The four of a box cross at its corners alone.
    final shows =
        pen.color.a < 1 &&
        crosses &&
        (strokes?.length != 4 || pen.color.a < .75);
    if (!lays || strokes == null || shows || pen.shader != null) {
      canvas.drawPath(
        dash == null ? line : SketchPen.dashPath(line, [dash.$1, dash.$2]),
        pen,
      );
      return;
    }
    final width = pen.strokeWidth, soft = _Mesh.pixel;
    var mesh = _laidOf[strokes];
    if (mesh == null || !mesh.isOf(pen.color, soft, width)) {
      mesh = _Mesh(pen.color, soft, width);
      for (final stroke in strokes) {
        final points = _dense(stroke);
        if (dash == null) {
          mesh.stroke(points);
        } else {
          _dashes(points, dash).forEach(mesh.stroke);
        }
      }
      _laidOf[strokes] = mesh;
    }
    mesh.fits ? mesh.paint(canvas) : canvas.drawPath(line, pen);
  }

  static List<List<Offset>> _dashes(List<Offset> line, (double, double) dash) {
    final (long, apart) = dash;
    final out = <List<Offset>>[];
    var drawn = true, left = long;
    var piece = [line.first];
    for (var i = 1; i < line.length; i++) {
      var from = line[i - 1];
      final to = line[i];
      while ((to - from).distance > left) {
        from += (to - from) / (to - from).distance * left;
        if (drawn) out.add([...piece, from]);
        piece = [from];
        drawn = !drawn;
        left = drawn ? long : apart;
      }
      left -= (to - from).distance;
      piece.add(to);
    }
    if (drawn && piece.length > 1) out.add(piece);
    return out;
  }

  /// Fills [edge], the closed outline of a box or loop of this class, with
  /// [color].
  @internal
  static void paper(Canvas canvas, Path edge, Color color) {
    final round = lays ? _edgeOf[edge] : null, soft = _Mesh.pixel;
    var mesh = round == null ? null : _laidOf[round];
    if (round != null && (mesh == null || !mesh.isOf(color, soft, 0))) {
      mesh = _Mesh(color, soft, 0);
      _laidOf[round] = mesh = mesh.fill(round) ? mesh : null;
    }
    mesh == null
        ? canvas.drawPath(edge, Paint()..color = color)
        : mesh.paint(canvas);
  }
}

// Triangles in one colour that fade over a pixel at their edges.
class _Mesh {
  _Mesh(this.color, this.soft, this.width)
    : _full = color.toARGB32(),
      _none = color.withValues(alpha: 0).toARGB32();

  final Color color;

  // How wide an edge fades, and a line's width.
  final double soft, width;

  final int _full, _none;
  final _places = <double>[];
  final _colors = <int>[];
  final _corners = <int>[];

  late final _laid = (
    places: Float32List.fromList(_places),
    colors: Int32List.fromList(_colors),
    corners: Uint16List.fromList(_corners),
  );

  // One of the screen's pixels.
  static double get pixel {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    return views.isEmpty ? 1 : 1 / views.first.devicePixelRatio;
  }

  bool isOf(Color color, double soft, double width) =>
      this.color == color && this.soft == soft && this.width == width;

  // Whether its triangles can be numbered.
  bool get fits => _colors.length <= 0xFFFF;

  int _add(Offset at, int color) {
    _places
      ..add(at.dx)
      ..add(at.dy);
    _colors.add(color);
    return _colors.length - 1;
  }

  // A band along [points] with round ends.
  void stroke(List<Offset> points) {
    // Points on top of each other give the band no direction.
    final line = [points.first];
    for (final at in points.skip(1)) {
      if ((at - line.last).distance > .4) line.add(at);
    }
    if (line.length > 1) {
      line.last = points.last;
    } else {
      // A stroke of no length is the dot of a round pen.
      line.add(line.first + const Offset(.01, 0));
    }
    final n = line.length;
    final half = width / 2;
    Offset toward(int i) {
      final d = line[math.min(i + 1, n - 1)] - line[math.max(i - 1, 0)];
      return d.distance == 0 ? const Offset(1, 0) : d / d.distance;
    }

    var begun = false;
    void cut(Offset at, Offset along, double half) {
      final across = Offset(-along.dy, along.dx);
      final inner = across * math.max(0, half - soft / 2);
      final outer = across * (half + soft / 2);
      final share = math.min(1.0, 2 * half / soft);
      final ink = share == 1
          ? _full
          : color.withValues(alpha: color.a * share).toARGB32();
      final first = _add(at - outer, _none);
      _add(at - inner, ink);
      _add(at + inner, ink);
      _add(at + outer, _none);
      if (begun) {
        for (var k = 0; k < 3; k++) {
          final a = first - 4 + k, b = first + k;
          _corners.addAll([a, a + 1, b, a + 1, b + 1, b]);
        }
      }
      begun = true;
    }

    // How far out a round end is cut, a share of its half.
    const out = [1.0, .9, .7, .4];
    final start = toward(0), end = toward(n - 1);
    for (final by in out) {
      cut(
        line.first - start * (half * by),
        start,
        half * math.sqrt(1 - by * by),
      );
    }
    for (var i = 0; i < n; i++) {
      cut(line[i], toward(i), half);
    }
    for (final by in out.reversed) {
      cut(line.last + end * (half * by), end, half * math.sqrt(1 - by * by));
    }
  }

  // Where the way from [a] to [b] crosses that from [c] to [d], if it does.
  static Offset? _crossing(Offset a, Offset b, Offset c, Offset d) {
    final one = b - a, other = d - c, apart = c - a;
    final turn = one.dx * other.dy - one.dy * other.dx;
    if (turn == 0) return null;
    final on = (apart.dx * other.dy - apart.dy * other.dx) / turn;
    final along = (apart.dx * one.dy - apart.dy * one.dx) / turn;
    return on < 0 || on > 1 || along < 0 || along > 1 ? null : a + one * on;
  }

  // The inside of the closed line [round], clockwise. False where not all of it
  // is in sight of its middle, as a horseshoe's isn't.
  bool fill(List<Offset> edge) {
    final middle = edge.reduce((a, b) => a + b) / edge.length.toDouble();
    // How far [b] lies back from [a] on the way round.
    double back(Offset a, Offset b) {
      final from = a - middle, to = b - middle;
      return (from.dy * to.dx - from.dx * to.dy) / math.max(1, from.distance);
    }

    // A corner goes back on itself as far as a hand is off there. Two triangles
    // on one place would show in a wash.
    // It begins over the middle, where no corner is.
    var top = 0;
    for (var i = 1; i < edge.length; i++) {
      double beside(int i) => edge[i].dy > middle.dy
          ? double.infinity
          : (edge[i].dx - middle.dx).abs();
      if (beside(i) < beside(top)) top = i;
    }
    final way = [edge[top]];
    Offset? before;
    for (final at in edge.skip(top + 1).followedBy(edge.take(top))) {
      if (before case final from?) {
        // Where the side that begins crosses the one that ended is the corner.
        for (var i = way.length - 1; i > math.max(0, way.length - 6); i--) {
          final corner = _crossing(way[i - 1], way[i], from, at);
          if (corner == null) continue;
          way.removeRange(i, way.length);
          if ((corner - way.last).distance > .01) way.add(corner);
          break;
        }
      }
      final by = back(way.last, at);
      if (by > 4) return false;
      if (by < 0) way.add(at);
      before = by < 0 ? null : at;
    }
    while (way.length > 3 && back(way.last, way.first) >= 0) {
      way.removeLast();
    }
    final n = way.length;
    if (n < 3) return false;
    final round = <(Offset inside, Offset outside)>[];
    for (var i = 0; i < n; i++) {
      // As far in from the side before as from the side after.
      Offset inOf(Offset from, Offset to) =>
          Offset(from.dy - to.dy, to.dx - from.dx) / (to - from).distance;
      final a = inOf(way[(i - 1 + n) % n], way[i]);
      final b = inOf(way[i], way[(i + 1) % n]);
      final inward =
          (a + b) / math.max(.5, 1 + a.dx * b.dx + a.dy * b.dy) * (soft / 2);
      final (inside, outside) = (way[i] + inward, way[i] - inward);
      if (round.isEmpty ||
          (back(round.last.$1, inside) < 0 &&
              back(round.last.$2, outside) < 0)) {
        round.add((inside, outside));
      }
    }
    while (round.length > 3 &&
        (back(round.last.$1, round.first.$1) >= 0 ||
            back(round.last.$2, round.first.$2) >= 0)) {
      round.removeLast();
    }
    final center = _add(middle, _full);
    for (final (i, (inside, outside)) in round.indexed) {
      final at = _add(inside, _full);
      _add(outside, _none);
      final next = i == round.length - 1 ? center + 1 : at + 2;
      _corners
        ..addAll([center, at, next])
        ..addAll([at, at + 1, next, at + 1, next + 1, next]);
    }
    return true;
  }

  void paint(Canvas canvas) {
    final (:places, :colors, :corners) = _laid;
    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      places,
      colors: colors,
      indices: corners,
    );
    // The triangles bring their colour; the paint names it for who looks on.
    canvas.drawVertices(
      vertices,
      BlendMode.dst,
      Paint()
        ..color = color.withValues(alpha: 1)
        ..strokeWidth = width,
    );
    vertices.dispose();
  }
}

/// How a surface in Sketch looks: its colour, outline, corners, hatching and
/// shadow. [SketchFrame] draws it round a widget.
///
/// ```dart
/// const SketchDecoration(fill: Color(0xFFFCFBF7), edge: Color(0xFF625E56))
/// ```
///
/// {@category Theme}
@immutable
class SketchDecoration {
  /// A surface with the given values.
  const SketchDecoration({
    this.fill,
    this.edge,
    this.stroke = 1.5,
    this.emphasis = 0,
    this.emphasisColor,
    this.overlay,
    this.hatch,
    this.hatchBand,
    this.focus,
    this.round = false,
    this.radii = BorderRadiusDirectional.zero,
    this.wobbleScale = 1,
    this.shape,
    this.shadows,
    this.drawnShadow,
  });

  /// The background colour; null draws none.
  final Color? fill;

  /// The colour of the outline; null draws none.
  final Color? edge;

  /// The width of the outline.
  final double stroke;

  /// How strong the second line is, from 0 for none to 1.
  final double emphasis;

  /// The colour of the second line; null uses [edge]. With a colour, the second
  /// line is drawn even if [SketchEffects.secondPass] leaves it out.
  final Color? emphasisColor;

  /// A colour over the background, such as while it is hovered or pressed.
  final Color? overlay;

  /// The colour of the lines that fill it; null draws none.
  final Color? hatch;

  /// The width of a band at the start that the lines fill; null fills the whole
  /// surface.
  final double? hatchBand;

  /// The colour of the lines that show the keyboard focus on a small control;
  /// null draws none.
  final Color? focus;

  /// Whether it is a circle, or a pill when it isn't square.
  final bool round;

  /// The radius of each corner.
  final BorderRadiusGeometry radii;

  /// How much the outline wobbles, relative to other surfaces.
  final double wobbleScale;

  /// Any other outline, such as a bevel, in place of [radii] and [round].
  final ShapeBorder? shape;

  /// Shadows below the surface, such as blurred ones.
  final List<BoxShadow>? shadows;

  /// A second outline below the surface, as [SketchThemeData.shadow]; null
  /// draws none.
  final SketchShadow? drawnShadow;

  /// A copy with the given values replaced.
  SketchDecoration copyWith({
    Color? fill,
    Color? edge,
    double? stroke,
    double? emphasis,
    Color? emphasisColor,
    Color? overlay,
    Color? hatch,
    double? hatchBand,
    Color? focus,
    bool? round,
    BorderRadiusGeometry? radii,
    double? wobbleScale,
    ShapeBorder? shape,
    List<BoxShadow>? shadows,
    SketchShadow? drawnShadow,
  }) => SketchDecoration(
    fill: fill ?? this.fill,
    edge: edge ?? this.edge,
    stroke: stroke ?? this.stroke,
    emphasis: emphasis ?? this.emphasis,
    emphasisColor: emphasisColor ?? this.emphasisColor,
    overlay: overlay ?? this.overlay,
    hatch: hatch ?? this.hatch,
    hatchBand: hatchBand ?? this.hatchBand,
    focus: focus ?? this.focus,
    round: round ?? this.round,
    radii: radii ?? this.radii,
    wobbleScale: wobbleScale ?? this.wobbleScale,
    shape: shape ?? this.shape,
    shadows: shadows ?? this.shadows,
    drawnShadow: drawnShadow ?? this.drawnShadow,
  );

  /// The decoration at [t] between [a] and [b].
  static SketchDecoration lerp(
    SketchDecoration a,
    SketchDecoration b,
    double t,
  ) {
    if (identical(a, b) || t >= 1) return b;
    if (t <= 0) return a;
    Color? c(Color? x, Color? y) => x == null && y == null
        ? null
        : Color.lerp(
            x ?? y!.withValues(alpha: 0),
            y ?? x!.withValues(alpha: 0),
            t,
          );
    return SketchDecoration(
      fill: c(a.fill, b.fill),
      edge: c(a.edge, b.edge),
      stroke: a.stroke + (b.stroke - a.stroke) * t,
      emphasis: a.emphasis + (b.emphasis - a.emphasis) * t,
      emphasisColor: c(a.emphasisColor, b.emphasisColor),
      overlay: c(a.overlay, b.overlay),
      hatch: c(a.hatch, b.hatch),
      hatchBand: t < 0.5 ? a.hatchBand : b.hatchBand,
      focus: c(a.focus, b.focus),
      round: t < 0.5 ? a.round : b.round,
      radii: BorderRadiusGeometry.lerp(a.radii, b.radii, t) ?? b.radii,
      wobbleScale: a.wobbleScale + (b.wobbleScale - a.wobbleScale) * t,
      shape: a.shape == null || b.shape == null
          ? (t < 0.5 ? a.shape : b.shape)
          : ShapeBorder.lerp(a.shape, b.shape, t),
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t),
      drawnShadow: SketchShadow.lerp(a.drawnShadow, b.drawnShadow, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SketchDecoration &&
      other.fill == fill &&
      other.edge == edge &&
      other.stroke == stroke &&
      other.emphasis == emphasis &&
      other.emphasisColor == emphasisColor &&
      other.overlay == overlay &&
      other.hatch == hatch &&
      other.hatchBand == hatchBand &&
      other.focus == focus &&
      other.round == round &&
      other.radii == radii &&
      other.wobbleScale == wobbleScale &&
      other.shape == shape &&
      listEquals(other.shadows, shadows) &&
      other.drawnShadow == drawnShadow;

  @override
  int get hashCode => Object.hash(
    fill,
    edge,
    stroke,
    emphasis,
    emphasisColor,
    overlay,
    hatch,
    hatchBand,
    focus,
    round,
    radii,
    wobbleScale,
    shape,
    shadows == null ? null : Object.hashAll(shadows!),
    drawnShadow,
  );
}

/// Draws a [SketchDecoration], for a component with a painter of its own. To
/// put one round a widget, use [SketchFrame].
///
/// {@category Theme}
class SketchDecorationPainter extends CustomPainter {
  /// A painter for [decoration].
  const SketchDecorationPainter({
    required this.decoration,
    required this.seed,
    required this.textDirection,
    this.effects = SketchEffects.full,
    this.pen = SketchPen.pencil,
    this.extendBelow = 0,
  });

  /// How the surface looks.
  final SketchDecoration decoration;

  /// The number that decides how the lines wobble; the same number draws the
  /// same lines. See [sketchSeed].
  final int seed;

  /// The text direction, for corners and a band that begin at the start.
  final TextDirection textDirection;

  /// The effects, such as how much the lines wobble.
  final SketchEffects effects;

  /// The pen for the outline.
  final SketchPen pen;

  /// How far it draws on below its box ([SketchFrame.extendBelow]).
  final double extendBelow;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    size = Size(size.width, size.height + extendBelow);
    final roughness = effects.line;
    final past = effects.past;
    final bowing = effects.bowing;
    final rect = Offset.zero & size;
    final short = size.shortestSide;
    final wobble =
        math.min(
          SketchMetrics.maxWobble * decoration.wobbleScale,
          SketchMetrics.wobble(size),
        ) *
        roughness;
    final over = SketchMetrics.overshootFor(size, past);
    final shape = decoration.shape;
    // A shape a style gives wins over the part's own round.
    final round = decoration.round && shape == null;
    final radii = round
        ? BorderRadius.circular(short / 2)
        : decoration.radii.resolve(textDirection);
    final rrect = radii.toRRect(rect);
    final looped = round || radii != BorderRadius.zero;
    Path outlineOf(Rect r) =>
        shape!.getOuterPath(r, textDirection: textDirection);
    // A steadier line moves inside its box, up to half its weight, so a
    // straight edge lands on whole pixels as a fine pen's does (a line
    // centred on the box's edge straddles two rows of half-tone); the drawn
    // hand's line straddles the edge.
    final steady = (1 - roughness).clamp(0.0, 1.0);
    final inset = decoration.stroke / 2 * steady;
    final lineRect = rect.deflate(inset);
    final lineRRect = rrect.deflate(inset);
    final edge = decoration.edge;
    final lined = edge != null && edge.a > 0;
    // The line, and the closed edge it bows along: the paper and the wash
    // follow it, so nothing shows between them (a dialog over the dim).
    final outline = lined && !round ? Path() : null;
    final line = !lined || round
        ? null
        : shape != null
        ? SketchPencil.trace(
            seed,
            outlineOf(lineRect),
            wobble: wobble,
            over: 0.12 * past,
            fill: outline,
            bowing: bowing,
          )
        : looped
        ? SketchPencil.loop(
            seed,
            lineRRect,
            wobble: wobble,
            over: 0.12 * past,
            fill: outline,
            bowing: bowing,
          )
        : SketchPencil.box(
            seed,
            lineRect,
            wobble: wobble,
            overshoot: over,
            fill: outline,
            bowing: bowing,
          );
    final circle = round && (size.width - size.height).abs() < 0.5;
    final roundWobble = math.min(1.4, 0.045 * short) * roughness;
    // Paper with no line of its own (a fill-only frame, a pill) is laid by
    // hand too, so its edge is never ruled.
    Path? laid;
    Path handPaper() => laid ??= () {
      final f = Path();
      if (shape != null) {
        SketchPencil.trace(
          seed,
          outlineOf(rect),
          wobble: wobble,
          over: 0,
          fill: f,
          bowing: bowing,
        );
      } else if (looped) {
        SketchPencil.loop(
          seed,
          rrect,
          wobble: wobble,
          over: 0,
          fill: f,
          bowing: bowing,
        );
      } else {
        SketchPencil.box(
          seed,
          rect,
          wobble: wobble,
          overshoot: 0,
          fill: f,
          bowing: bowing,
        );
      }
      return f;
    }();
    final shadows = decoration.shadows;
    if (shadows != null) {
      for (final s in shadows) {
        final grown = rect.inflate(s.spreadRadius);
        final cast = shape != null
            ? outlineOf(grown)
            : (Path()..addRRect(
                round
                    ? RRect.fromRectAndRadius(
                        grown,
                        Radius.circular(grown.shortestSide / 2),
                      )
                    : radii.toRRect(grown),
              ));
        canvas.drawPath(cast.shift(s.offset), s.toPaint());
      }
    }
    final drawn = decoration.drawnShadow;
    final drawnInk = drawn?.color ?? edge ?? decoration.fill;
    if (drawn != null && drawnInk != null && drawnInk.a > 0) {
      // The part's own outline again, toward the inline end and down.
      final o = drawn.offset;
      final shift = Offset(
        textDirection == TextDirection.rtl ? -o.dx : o.dx,
        o.dy,
      );
      final cast =
          (outline ??
                  (circle
                      ? SketchPencil.disc(seed, rect, wobble: roundWobble)
                      : handPaper()))
              .shift(shift);
      final h = drawn.hatch;
      if (h == null || h.pattern == SketchHatchPattern.solid) {
        canvas.drawPath(cast, Paint()..color = drawnInk);
      } else {
        canvas
          ..save()
          ..clipPath(cast);
        h.paint(
          canvas,
          rect.shift(shift).inflate(2),
          seed: seed ^ 0x73686477,
          gap: 3.6,
          width: 1.1,
          color: drawnInk,
        );
        canvas.restore();
      }
    }
    final emphasis = decoration.emphasis.clamp(0.0, 1.0);
    final pass = effects.secondPass;
    // A second pencil's pass shows even where the effects leave the pass out.
    final passes =
        pass != SketchSecondPass.off || decoration.emphasisColor != null;
    // With no second pass the one line is drawn heavier for emphasis.
    final weight =
        decoration.stroke *
        (pass == SketchSecondPass.off ? 1 + heavierShare * emphasis : 1);
    // A dot whose fill is its line's ink (a chosen day, a step done) is
    // filled to the line itself: an offset fill would show the paper in a
    // sliver between them.
    void paper(Color color) => outline != null
        ? SketchPencil.paper(canvas, outline, color)
        : circle
        ? SketchPencil.paper(
            canvas,
            lined && color == edge
                ? SketchPencil.circle(
                    seed,
                    rect.deflate(weight / 2),
                    wobble: roundWobble,
                    overlap: 0.1,
                  )
                : SketchPencil.disc(seed, rect, wobble: roundWobble),
            color,
          )
        : SketchPencil.paper(canvas, handPaper(), color);
    final fill = decoration.fill;
    if (fill != null && fill.a > 0) paper(fill);
    final wash = decoration.overlay;
    if (wash != null && wash.a > 0) paper(wash);
    final hatch = decoration.hatch;
    if (hatch != null && hatch.a > 0) {
      final band = decoration.hatchBand;
      canvas.save();
      if (shape != null) {
        canvas.clipPath(outlineOf(rect));
      } else {
        canvas.clipRRect(rrect);
      }
      if (band != null) {
        final start = textDirection == TextDirection.rtl
            ? Rect.fromLTWH(size.width - band, 0, band, size.height)
            : Rect.fromLTWH(0, 0, band, size.height);
        canvas.clipRect(start);
      }
      final pattern = effects.hatch;
      if (pattern.pattern == SketchHatchPattern.solid) {
        // A band is a tag's mark: flat, it is the ink itself, as a progress
        // bar's value is; a whole shape takes a tint.
        canvas.drawRect(
          rect.inflate(2),
          Paint()
            ..color = band == null
                ? hatch.withValues(alpha: hatch.a * flatShare)
                : hatch,
        );
      } else {
        pattern.paint(
          canvas,
          band == null ? rect : rect.inflate(2),
          seed: seed ^ 0x5bd1e995,
          gap: band == null ? 3.6 : 3.2,
          width: 1.1,
          color: hatch,
        );
      }
      canvas.restore();
      if (band != null && decoration.edge != null) {
        final x = textDirection == TextDirection.rtl
            ? size.width - band - 0.5
            : band + 0.5;
        final p = Path();
        SketchPencil.stroke(
          p,
          SketchRandom(seed ^ 0x27d4eb2d),
          Offset(x, 1),
          Offset(x, size.height - 1),
          0.6 * roughness,
          0.3 * past,
        );
        canvas.drawPath(
          p,
          Paint()
            ..color = decoration.edge!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }
    final focus = decoration.focus;
    if (focus != null && focus.a > 0) {
      final inside = rrect.deflate(decoration.stroke / 2 + 1.4);
      if (!inside.isEmpty) {
        canvas.save();
        if (shape != null) {
          canvas.clipPath(outlineOf(rect.deflate(decoration.stroke / 2 + 1.4)));
        } else {
          canvas.clipRRect(inside);
        }
        if (effects.hatch.pattern == SketchHatchPattern.solid) {
          canvas.drawRect(
            rect,
            Paint()..color = focus.withValues(alpha: focus.a * flatFocusShare),
          );
        } else {
          // The falling diagonal: the status hatch's mirror.
          effects.hatch.paint(
            canvas,
            rect,
            seed: seed ^ 0x1b873593,
            gap: 4.6,
            width: 1,
            color: focus,
            wobble: 0.3,
            falling: true,
          );
        }
        canvas.restore();
      }
    }
    if (!lined) return;
    final apart = pass == SketchSecondPass.close ? 0.5 : 1.1;
    if (round) {
      final brush = Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      Path round(int seed, double grow, double w) => circle
          ? SketchPencil.circle(
              seed,
              rect.deflate(weight / 2).inflate(grow),
              wobble: roundWobble,
              overlap: 0.1,
            )
          : SketchPencil.loop(
              seed,
              rrect.deflate(weight / 2).inflate(grow),
              wobble: wobble,
              over: 0.08,
            );
      pen.draw(canvas, round(seed, 0, weight), brush, seed: seed);
      if (emphasis > 0 && passes) {
        final passInk = decoration.emphasisColor ?? edge;
        final second = (seed * 31 + 0x9E3779B9) & 0xFFFFFFFF;
        pen.draw(
          canvas,
          round(second, apart, decoration.stroke * 0.8),
          brush
            ..strokeWidth = decoration.stroke * 0.8
            ..color = passInk.withValues(
              alpha: passInk.a * 0.8 * decoration.emphasis.clamp(0.0, 1.0),
            ),
          seed: second,
        );
      }
      return;
    }
    final brush = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = weight
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    pen.draw(canvas, line!, brush, seed: seed);
    if (emphasis > 0 && passes) {
      final passInk = decoration.emphasisColor ?? edge;
      final second = (seed * 31 + 0x9E3779B9) & 0xFFFFFFFF;
      // The second pass follows the first line's drift (its seed) a little
      // outside it, with corners of its own: two passes of one hand, never
      // two lines wandering apart.
      pen.draw(
        canvas,
        shape != null
            ? SketchPencil.trace(
                seed,
                outlineOf(lineRect.inflate(apart)),
                wobble: wobble,
                over: 0.05 * past,
                bowing: bowing,
              )
            : looped
            ? SketchPencil.loop(
                seed,
                lineRRect.inflate(apart),
                wobble: wobble,
                over: 0.05 * past,
                bowing: bowing,
              )
            : SketchPencil.box(
                seed,
                lineRect.inflate(pass == SketchSecondPass.close ? 0.6 : 1.2),
                wobble: wobble,
                overshoot: over,
                corners: second,
                bowing: bowing,
              ),
        brush
          ..strokeWidth = decoration.stroke * 0.8
          ..color = passInk.withValues(
            alpha: passInk.a * 0.8 * decoration.emphasis.clamp(0.0, 1.0),
          ),
        seed: second,
      );
    }
  }

  /// The opacity of a hatching without lines.
  static const double flatShare = 0.5;

  /// The opacity of the focus colour in a small control when the hatching has
  /// no lines.
  static const double flatFocusShare = 0.3;

  /// How much wider the outline gets when there is no second line.
  static const double heavierShare = 0.6;

  @override
  bool shouldRepaint(SketchDecorationPainter old) =>
      old.decoration != decoration ||
      old.seed != seed ||
      old.textDirection != textDirection ||
      old.effects != effects ||
      old.pen != pen ||
      old.extendBelow != extendBelow;
}

int _nextSeed = 0x2453;

/// Draws a [SketchDecoration] behind [child], and animates when it changes.
/// With Reduce Motion it changes at once.
///
/// ```dart
/// SketchFrame(decoration: SketchDecoration(fill: colors.surface, edge: colors.pencil), child: Padding(padding: const EdgeInsets.all(16), child: content))
/// ```
///
/// {@category Lists and data}
class SketchFrame extends StatefulWidget {
  /// A surface behind [child].
  const SketchFrame({
    super.key,
    required this.decoration,
    this.child,
    this.foreground,
    this.builder,
    this.seed,
    this.spring,
    this.extendBelow = 0,
  }) : assert(child == null || builder == null, 'child or builder, not both'),
       assert(
         (foreground == null) == (builder == null),
         'builder is given the foreground',
       ),
       assert(extendBelow >= 0);

  /// How the surface looks.
  final SketchDecoration decoration;

  /// How far it is drawn on below its box, 0 by default. Use it for a panel at
  /// the bottom of the screen, so that no edge shows along it.
  final double extendBelow;

  /// What is inside.
  final Widget? child;

  /// The colour of the text and icons that [builder] builds.
  final Color? foreground;

  /// Builds the content in place of [child], with the current text colour. That
  /// changes on the way when the surface goes from light to dark. Give it a
  /// [foreground].
  final Widget Function(BuildContext context, Color foreground)? builder;

  /// The number that decides how the lines wobble; null gives each surface its
  /// own. See [sketchSeed].
  final int? seed;

  /// The spring of a change; null uses [SketchMotion.state].
  final ({double dampingRatio, double stiffness})? spring;

  @override
  State<SketchFrame> createState() => _SketchFrameState();
}

class _SketchFrameState extends State<SketchFrame>
    with SingleTickerProviderStateMixin {
  late final int _ownSeed = (_nextSeed =
      (_nextSeed * 1103515245 + 12345) & 0x7FFFFFFF);
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: 1,
  );
  late SketchDecoration _from = widget.decoration;
  late SketchDecoration _to = widget.decoration;
  late Color? _fromForeground = widget.foreground;
  // The theme the ink was last drawn in: a new ink that comes with a new
  // theme follows the theme's own move, frame by frame, with no spring of
  // its own behind it.
  SketchThemeData? _theme;

  @override
  void didUpdateWidget(SketchFrame old) {
    super.didUpdateWidget(old);
    if (widget.decoration == _to) return;
    _fromForeground = _foreground(old.foreground);
    _from = SketchDecoration.lerp(_from, _to, _t.value);
    _to = widget.decoration;
    final theme = SketchTheme.of(context);
    final themed =
        _theme != null && !identical(theme, _theme) && theme != _theme;
    if (themed || rawReduceMotionOf(context)) {
      _t
        ..stop()
        ..value = 1;
      _from = _to;
      _fromForeground = widget.foreground;
      return;
    }
    final s = widget.spring ?? SketchMotion.of(context).stateSpring;
    _t
      ..value = 0
      ..springTo(
        1,
        rawSpring(dampingRatio: s.dampingRatio, stiffness: s.stiffness),
      );
  }

  // The words' colour by now, on the way to [to].
  Color? _foreground(Color? to) => switch ((_fromForeground, to)) {
    (final a?, final b?) => RawPalette.lerpForeground(
      a,
      b,
      _t.value,
      onA: _from.fill ?? _bare,
      onB: _to.fill ?? _bare,
      page: SketchTheme.of(context).colors.surface,
    ),
    _ => to,
  };

  static const _bare = Color(0x00000000);

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    _theme = theme;
    final direction = Directionality.of(context);
    final seed = widget.seed ?? _ownSeed;
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => CustomPaint(
        painter: SketchDecorationPainter(
          decoration: _t.value >= 1
              ? _to
              : SketchDecoration.lerp(_from, _to, _t.value),
          seed: seed,
          textDirection: direction,
          effects: theme.effects,
          pen: theme.pen,
          extendBelow: widget.extendBelow,
        ),
        child:
            widget.builder?.call(context, _foreground(widget.foreground)!) ??
            child,
      ),
    );
  }
}

/// A line along one side of [child], such as below a title or beside a panel.
///
/// ```dart
/// SketchRule(color: colors.pencil, side: AxisDirection.down)
/// ```
///
/// {@category Lists and data}
class SketchRule extends StatelessWidget {
  /// A line along [side] of [child].
  const SketchRule({
    super.key,
    required this.color,
    this.side = AxisDirection.down,
    this.width = 1.2,
    this.seed,
    this.child,
  });

  /// The colour.
  final Color color;

  /// The side it is on. In a right-to-left language left and right change
  /// places.
  final AxisDirection side;

  /// The width of the line.
  final double width;

  /// The number that decides how the line wobbles; null uses the same one for
  /// each [side]. See [sketchSeed].
  final int? seed;

  /// What it is on.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return CustomPaint(
      foregroundPainter: _RulePainter(
        color: color,
        side: side,
        width: width,
        seed: seed ?? sketchSeed(side),
        rtl: Directionality.of(context) == TextDirection.rtl,
        roughness: theme.effects.line,
        bowing: theme.effects.bowing,
        pen: theme.pen,
      ),
      child: child,
    );
  }
}

class _RulePainter extends CustomPainter {
  const _RulePainter({
    required this.color,
    required this.side,
    required this.width,
    required this.seed,
    required this.rtl,
    required this.roughness,
    required this.bowing,
    required this.pen,
  });

  final Color color;
  final AxisDirection side;
  final double width;
  final int seed;
  final bool rtl;
  final double roughness;
  final double bowing;
  final SketchPen pen;

  @override
  void paint(Canvas canvas, Size size) {
    final end = rtl ? 0.5 : size.width - 0.5;
    final start = rtl ? size.width - 0.5 : 0.5;
    final (a, b) = switch (side) {
      AxisDirection.down => (
        Offset(0, size.height - 0.5),
        Offset(size.width, size.height - 0.5),
      ),
      AxisDirection.up => (const Offset(0, 0.5), Offset(size.width, 0.5)),
      AxisDirection.right => (Offset(end, 0), Offset(end, size.height)),
      AxisDirection.left => (Offset(start, 0), Offset(start, size.height)),
    };
    final p = Path();
    // Drawn so its wander leans into the box (the stroke's left hand), its
    // ends on the ruler's line, where a rule beside it (the next pane's
    // header) meets it.
    final middle = size.center(Offset.zero);
    final d = b - a;
    final lean = Offset(-d.dy, d.dx);
    final (from, to) = lean.dx * (middle - a).dx + lean.dy * (middle - a).dy < 0
        ? (b, a)
        : (a, b);
    // Two rules of one seed and different lengths are different lines.
    SketchPencil.stroke(
      p,
      SketchRandom(seed * 31 + (b - a).distance.round()),
      from,
      to,
      // A long rule (a side column's end) sways a little more, so it never
      // reads ruled over a window's height.
      math.max(
            SketchMetrics.maxWobble,
            math.min(2.4, (b - a).distance * 0.004),
          ) *
          roughness,
      0,
      inside: true,
      anchored: true,
      bow: bowing == 0
          ? 0
          : bowing * (b - a).distance * 0.01 * (seed & 1 == 0 ? 1 : -1),
    );
    // The line wanders inside its box, never past where a ruler's would
    // stand: a clip at the box (a list's next row, a scroll's edge) never
    // cuts it flat.
    final across = side == AxisDirection.up || side == AxisDirection.down;
    final at = across ? a.dy : a.dx;
    final outer = at > (across ? size.height : size.width) / 2;
    final bounds = p.getBounds();
    final low = across ? bounds.top : bounds.left;
    final high = across ? bounds.bottom : bounds.right;
    final shift = outer ? math.min(0.0, at - high) : math.max(0.0, at - low);
    canvas
      ..save()
      ..translate(across ? 0 : shift, across ? shift : 0);
    pen.draw(
      canvas,
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
      seed: seed,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RulePainter old) =>
      old.color != color ||
      old.side != side ||
      old.width != width ||
      old.seed != seed ||
      old.rtl != rtl ||
      old.roughness != roughness ||
      old.bowing != bowing ||
      old.pen != pen;
}

/// A zigzag line under [child], a text, while [shown] is true. Sketch's
/// components show the keyboard focus with it.
///
/// ```dart
/// SketchScribble(shown: focused, color: colors.accent, child: Text('Save'))
/// ```
///
/// {@category Theme}
class SketchScribble extends StatefulWidget {
  /// A zigzag line under [child] while [shown] is true.
  const SketchScribble({
    super.key,
    required this.shown,
    required this.child,
    this.color,
    this.seed,
    this.gap = 1,
    this.band = 3.6,
    this.width,
  });

  /// Whether the line shows.
  final bool shown;

  /// The text above the line.
  final Widget child;

  /// The colour; null uses the accent colour.
  final Color? color;

  /// The number that decides how the line looks. See [sketchSeed].
  final int? seed;

  /// The space between the text and the line.
  final double gap;

  /// The height of the zigzag.
  final double band;

  /// The length of the line; null uses the width of the text.
  final double? width;

  @override
  State<SketchScribble> createState() => _SketchScribbleState();
}

class _SketchScribbleState extends State<SketchScribble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: widget.shown ? 1 : 0,
  );
  // Drawing on (from the start) or fading out.
  late bool _drawing = widget.shown;

  @override
  void didUpdateWidget(SketchScribble old) {
    super.didUpdateWidget(old);
    if (widget.shown == old.shown) return;
    final still = rawReduceMotionOf(context);
    final s = SketchMotion.of(context).scribbleSpring;
    if (widget.shown) {
      _drawing = true;
      // Without draw-on (SketchEffects.drawOn) it appears whole.
      if (still || !SketchTheme.of(context).effects.drawOn) {
        _t.value = 1;
      } else {
        _t
          ..value = 0
          ..springTo(
            1,
            rawSpring(dampingRatio: s.dampingRatio, stiffness: s.stiffness),
          );
      }
    } else {
      _drawing = false;
      if (still) {
        _t.value = 0;
      } else {
        _t.springTo(
          0,
          rawSpring(dampingRatio: s.dampingRatio, stiffness: s.stiffness * 1.5),
        );
      }
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => _ScribbleInk(
        painter: _t.value <= 0.001
            ? null
            : _ScribblePainter(
                t: _t.value.clamp(0.0, 1.0),
                drawing: _drawing,
                color: widget.color ?? theme.colors.accent,
                seed: widget.seed ?? 0x51ab,
                gap: widget.gap,
                band: widget.band,
                width: widget.width,
                direction: Directionality.of(context),
              ),
        child: child,
      ),
    );
  }
}

// The words, then the zigzag under them, broken wherever the words' ink
// comes within [_RenderScribbleInk.clearance] of it, as a printed underline
// skips a descender: an Arabic letter's dots, the hamza under an alif and a
// y's tail stay whole. Words that composite their own layers keep the
// zigzag whole.
class _ScribbleInk extends SingleChildRenderObjectWidget {
  const _ScribbleInk({required this.painter, super.child});

  final _ScribblePainter? painter;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScribbleInk(painter);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderScribbleInk renderObject,
  ) {
    renderObject.painter = painter;
  }
}

class _RenderScribbleInk extends RenderProxyBox {
  _RenderScribbleInk(this._painter);

  /// The space round the text where the line isn't drawn.
  static const double clearance = 1.6;

  _ScribblePainter? _painter;

  set painter(_ScribblePainter? value) {
    final old = _painter;
    _painter = value;
    if (old == null || value == null
        ? old != value
        : value.shouldRepaint(old)) {
      markNeedsPaint();
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final painter = _painter;
    if (painter == null) return;
    final canvas = context.canvas;
    final bounds = (offset & size)
        .expandToInclude(painter.lane(size).shift(offset))
        .inflate(4);
    canvas
      ..saveLayer(bounds, Paint())
      ..save()
      ..translate(offset.dx, offset.dy);
    painter.paint(canvas, size);
    canvas.restore();
    final words = child;
    if (words != null && !needsCompositing) {
      // The words once more, grown by the clearance, wipe the zigzag where
      // they reach it.
      canvas.saveLayer(
        bounds,
        Paint()
          ..blendMode = BlendMode.dstOut
          ..imageFilter = ui.ImageFilter.dilate(
            radiusX: clearance,
            radiusY: clearance,
          ),
      );
      context.paintChild(words, offset);
      canvas.restore();
    }
    canvas.restore();
  }
}

class _ScribblePainter extends CustomPainter {
  const _ScribblePainter({
    required this.t,
    required this.drawing,
    required this.color,
    required this.seed,
    required this.gap,
    required this.band,
    required this.width,
    required this.direction,
  });

  final double t;
  final bool drawing;
  final Color color;
  final int seed;
  final double gap;
  final double band;
  final double? width;
  final TextDirection direction;

  /// The area of the line below a text of [size].
  Rect lane(Size size) {
    final w = math.max(12.0, width ?? size.width);
    final left = direction == TextDirection.rtl ? size.width - w : 0.0;
    return Rect.fromLTWH(left, size.height + gap, w, band);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = SketchPencil.zigzag(seed, lane(size), direction);
    canvas.drawPath(
      drawing ? SketchPencil.drawn(path, t) : path,
      Paint()
        ..color = drawing ? color : color.withValues(alpha: color.a * t)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ScribblePainter old) =>
      old.t != t ||
      old.drawing != drawing ||
      old.color != color ||
      old.seed != seed ||
      old.gap != gap ||
      old.band != band ||
      old.width != width ||
      old.direction != direction;
}

/// Draws a check mark, such as for a selected row of your own. Give it to a
/// `CustomPaint`.
///
/// ```dart
/// CustomPaint(size: const Size.square(18), painter: SketchTickPainter(SketchTheme.of(context).colors.accent))
/// ```
///
/// {@category Theme}
class SketchTickPainter extends CustomPainter {
  /// A check mark in [color].
  const SketchTickPainter(this.color, {this.seed = 0x7469, this.roughness = 1});

  /// The colour.
  final Color color;

  /// The number that decides how the lines wobble; the same number draws the
  /// same lines.
  final int seed;

  /// How much the lines wobble, from 0 to 1. Use [SketchEffects.line] of the
  /// theme.
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final r = SketchRandom(seed);
    final w = size.width;
    final h = size.height;
    final p = Path();
    SketchPencil.stroke(
      p,
      r,
      Offset(w * 0.12, h * 0.52),
      Offset(w * 0.4, h * 0.8),
      1.2 * roughness,
      0.6 * roughness,
    );
    SketchPencil.stroke(
      p,
      r,
      Offset(w * 0.38, h * 0.8),
      Offset(w * 0.9, h * 0.18),
      1.5 * roughness,
      1.2 * roughness,
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(SketchTickPainter old) =>
      old.color != color || old.seed != seed || old.roughness != roughness;
}
