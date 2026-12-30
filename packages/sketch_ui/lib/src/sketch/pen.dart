/// Sketch's pens: how its lines are drawn.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'pencil.dart';

/// The pen that Sketch's lines are drawn with, such as a pencil or chalk. Set
/// it in [SketchThemeData.pen]; [pencil] is the default.
///
/// With a wide pen, use a [SketchHatch] with more space between its lines, such
/// as [SketchHatch.sparse].
///
/// ```dart
/// SketchThemeData.light().copyWith(pen: SketchPen.marker)
/// ```
///
/// {@category Theme}
@immutable
class SketchPen with Diagnosticable {
  /// A pen with the given values; the defaults are those of [pencil].
  const SketchPen({
    this.weight = 1,
    this.taper = 0,
    this.grain = 0,
    this.opacity = 1,
    this.jitter = 0,
    this.cap = StrokeCap.round,
    this.dash,
  });

  /// A pencil. The default.
  static const SketchPen pencil = SketchPen();

  /// A fine pen: a thinner line with square ends.
  static const SketchPen fineliner = SketchPen(
    weight: 0.75,
    cap: StrokeCap.butt,
  );

  /// A ballpoint pen: a slightly thinner line that gets thin at its ends.
  static const SketchPen ballpoint = SketchPen(
    weight: 0.85,
    taper: 0.45,
    opacity: 0.92,
  );

  /// A marker: a wide line that is slightly transparent.
  static const SketchPen marker = SketchPen(weight: 1.9, opacity: 0.86);

  /// Charcoal: a wide, broken line with a rough edge.
  static const SketchPen charcoal = SketchPen(
    weight: 1.6,
    grain: 0.35,
    opacity: 0.85,
    jitter: 0.8,
  );

  /// A crayon: a wide line, a little broken, with a rough edge.
  static const SketchPen crayon = SketchPen(
    weight: 1.5,
    grain: 0.22,
    jitter: 0.5,
  );

  /// Chalk: a wide, very broken line.
  static const SketchPen chalk = SketchPen(
    weight: 1.4,
    grain: 0.45,
    opacity: 0.92,
  );

  /// The pens by name.
  static const Map<String, SketchPen> pens = {
    'pencil': pencil,
    'fineliner': fineliner,
    'ballpoint': ballpoint,
    'marker': marker,
    'charcoal': charcoal,
    'crayon': crayon,
    'chalk': chalk,
  };

  /// How thick the lines are: 1 is the default, and 2 is twice as thick.
  final double weight;

  /// How much thinner a line gets at its ends, from 0 to 1: 0 is not at all,
  /// and 0.5 is to half its width.
  final double taper;

  /// How broken the line is, from 0 for not at all to 1.
  final double grain;

  /// How opaque the colour is, from 0 to 1.
  final double opacity;

  /// How far a second, rough line is from the first one, in pixels; 0 draws
  /// none.
  final double jitter;

  /// How a line ends.
  final StrokeCap cap;

  /// The lengths of the dashes and gaps of a line, such as `[6, 4]`; null for a
  /// solid one.
  final List<double>? dash;

  /// A copy with the given values replaced.
  SketchPen copyWith({
    double? weight,
    double? taper,
    double? grain,
    double? opacity,
    double? jitter,
    StrokeCap? cap,
    List<double>? dash,
  }) => SketchPen(
    weight: weight ?? this.weight,
    taper: taper ?? this.taper,
    grain: grain ?? this.grain,
    opacity: opacity ?? this.opacity,
    jitter: jitter ?? this.jitter,
    cap: cap ?? this.cap,
    dash: dash ?? this.dash,
  );

  /// The pen at [t] between [a] and [b].
  static SketchPen lerp(SketchPen a, SketchPen b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    double n(double x, double y) => x + (y - x) * t;
    return SketchPen(
      weight: n(a.weight, b.weight),
      taper: n(a.taper, b.taper),
      grain: n(a.grain, b.grain),
      opacity: n(a.opacity, b.opacity),
      jitter: n(a.jitter, b.jitter),
      cap: t < 0.5 ? a.cap : b.cap,
      dash: t < 0.5 ? a.dash : b.dash,
    );
  }

  /// Draws [path] with this pen, in the colour and the width of [paint]. [seed]
  /// decides where a broken line has its gaps.
  void draw(Canvas canvas, Path path, Paint paint, {int seed = 0}) {
    if (this == pencil) {
      SketchPencil.ink(canvas, path, paint);
      return;
    }
    final w = paint.strokeWidth * weight;
    var line = path;
    final dashes = dash;
    if (dashes != null && dashes.any((d) => d > 0)) {
      line = dashPath(line, dashes);
    }
    if (grain > 0) line = _grained(line, grain, seed);
    final ink = Paint()
      ..color = paint.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * (1 - taper)
      ..strokeCap = cap
      ..strokeJoin = StrokeJoin.round;
    // The ragged edge that stays within the line, or a fifth of a pixel beside it, is
    // not seen in a see-through ink: it has the line's own colour.
    final ragged = opacity < 1 && jitter * 0.72 <= w / 4 + 0.2 ? 0.0 : jitter;
    if (opacity < 1 && ragged <= 0) {
      _drawThin(canvas, line, ink, w);
      return;
    }
    final faded = opacity < 1;
    if (faded) {
      canvas.saveLayer(
        null,
        Paint()..color = const Color(0xFF000000).withValues(alpha: opacity),
      );
    }
    canvas.drawPath(line, ink);
    if (taper > 0) {
      // Pressure: the middle of each stroke drawn again, wider each time,
      // so its ends run thinner than its middle.
      for (var k = 1; k <= 3; k++) {
        final middle = _middles(line, 0.12 * k * taper);
        canvas.drawPath(
          middle,
          ink..strokeWidth = w * (1 - taper * (1 - k / 3)),
        );
      }
    }
    if (jitter > 0) {
      canvas.drawPath(
        line.shift(Offset(jitter * 0.6, jitter * 0.4)),
        ink
          ..strokeWidth = w * 0.5
          ..color = paint.color.withValues(alpha: paint.color.a * 0.45),
      );
    }
    if (faded) canvas.restore();
  }

  // [line] in see-through [ink], [w] wide at its middle: one drawing where its width is
  // one, else a drawing for each width, of the pieces that have it, so that no two lie
  // on each other. No layer: a phone's browser draws one in passes of its own, in every
  // frame.
  void _drawThin(Canvas canvas, Path line, Paint ink, double w) {
    final color = ink.color;
    if (taper <= 0) {
      ink.color = color.withValues(alpha: color.a * opacity);
      canvas.drawPath(line, ink);
      return;
    }
    double wide(int k) => w * (1 - taper * (1 - k / 3));
    // Where the pen went over a line again, a little wider, the edges it left before
    // darken the pixel at the new one. Not with Impeller, which knows how much of a
    // pixel is covered in all.
    final again = ui.ImageFilter.isShaderFilterSupported
        ? 0.0
        : 0.07 /
              (ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ??
                  3);
    final metrics = line.computeMetrics().toList();
    for (var k = 0; k <= 3; k++) {
      final pieces = Path();
      for (final metric in metrics) {
        final long = metric.length;
        double from(int k) => long * 0.12 * k * taper;
        if (k == 3) {
          pieces.addPath(
            metric.extractPath(from(3), long - from(3)),
            Offset.zero,
          );
          continue;
        }
        // To where the round end of the next, wider piece begins.
        final to = from(k + 1) - wide(k + 1) / 2;
        if (to <= from(k)) continue;
        pieces
          ..addPath(metric.extractPath(from(k), to), Offset.zero)
          ..addPath(metric.extractPath(long - to, long - from(k)), Offset.zero);
      }
      // A clear ink is stronger where the pen went over it again.
      final strength = 1 - math.pow(1 - color.a, k + 1);
      canvas.drawPath(
        pieces,
        ink
          ..strokeWidth = wide(k) + again * k
          ..color = color.withValues(alpha: strength * opacity),
      );
    }
  }

  /// The [source] in dashes; [pattern] has the lengths of the dashes and gaps
  /// in turn.
  static Path dashPath(Path source, List<double> pattern) {
    final out = Path();
    if (pattern.isEmpty || !pattern.any((d) => d > 0)) return source;
    for (final metric in source.computeMetrics()) {
      var at = 0.0;
      var i = 0;
      while (at < metric.length) {
        final step = math.max(0.0, pattern[i % pattern.length]);
        if (i.isEven && step > 0) {
          out.addPath(metric.extractPath(at, at + step), Offset.zero);
        }
        at += step;
        i++;
        if (step == 0 && i > pattern.length * 2) break;
      }
    }
    return out;
  }

  // Each stroke of [source] without [share] of its length at either end.
  static Path _middles(Path source, double share) {
    final out = Path();
    for (final metric in source.computeMetrics()) {
      final cut = metric.length * share;
      if (metric.length - 2 * cut <= 0) continue;
      out.addPath(metric.extractPath(cut, metric.length - cut), Offset.zero);
    }
    return out;
  }

  // [source] with short breaks where the paper's tooth shows: pieces 2.5 to
  // 7.5 long, each gap up to three times [grain] of the line's own length.
  static Path _grained(Path source, double grain, int seed) {
    final r = SketchRandom(seed ^ 0x67726e);
    final out = Path();
    for (final metric in source.computeMetrics()) {
      var at = 0.0;
      while (at < metric.length) {
        final piece = 2.5 + r.next() * 5;
        out.addPath(metric.extractPath(at, at + piece), Offset.zero);
        at += piece + grain * (0.8 + r.next() * 2.2);
      }
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is SketchPen &&
      other.weight == weight &&
      other.taper == taper &&
      other.grain == grain &&
      other.opacity == opacity &&
      other.jitter == jitter &&
      other.cap == cap &&
      listEquals(other.dash, dash);

  @override
  int get hashCode => Object.hash(
    weight,
    taper,
    grain,
    opacity,
    jitter,
    cap,
    dash == null ? null : Object.hashAll(dash!),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('weight', weight, defaultValue: 1))
      ..add(DoubleProperty('taper', taper, defaultValue: 0))
      ..add(DoubleProperty('grain', grain, defaultValue: 0))
      ..add(DoubleProperty('opacity', opacity, defaultValue: 1))
      ..add(DoubleProperty('jitter', jitter, defaultValue: 0))
      ..add(EnumProperty<StrokeCap>('cap', cap, defaultValue: StrokeCap.round))
      ..add(IterableProperty<double>('dash', dash, defaultValue: null));
  }
}
