// The print's own options, each a value an app sets on the theme: the pen that inks every rim, the screen that tints a
// ground, the plate a part stands on, and how the keyboard's focus shows. Comic's own are the defaults: a technical pen,
// Ben-Day dots, a plate down and to the end, a part that pops.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:ui_core/ui_core.dart'
    show RawMarks, RawPattern, RawPatternKind, tileShader;

import 'print.dart' show ComicScreenGrid;

/// The kinds of a [ComicPen].
enum ComicPenKind {
  /// An even line. This is Comic's own.
  technical,

  /// A brush: the line gets thicker and thinner along a side.
  brush,

  /// A felt pen: a thicker line with round ends and slightly uneven edges.
  marker,

  /// A pen with a flat nib: the line is thin in one direction and thick across
  /// it.
  nib,
}

/// The pen that all outlines are drawn with: its kind and its width.
///
/// Set it as [ComicThemeData.pen].
///
/// ```dart
/// final theme = ComicThemeData(pen: const ComicPen(kind: ComicPenKind.brush, weight: 3));
/// ```
@immutable
class ComicPen with Diagnosticable {
  /// A pen of [kind].
  const ComicPen({
    this.kind = ComicPenKind.technical,
    this.weight,
    this.angle = -math.pi / 12,
    this.seed = 0,
  });

  /// An even line. This is Comic's own.
  static const ComicPen technical = ComicPen();

  /// A brush.
  static const ComicPen brush = ComicPen(kind: ComicPenKind.brush);

  /// A felt pen.
  static const ComicPen marker = ComicPen(kind: ComicPenKind.marker);

  /// A pen with a flat nib.
  static const ComicPen nib = ComicPen(kind: ComicPenKind.nib);

  /// The kind.
  final ComicPenKind kind;

  /// The width of the line in logical pixels; that of the theme's shapes when
  /// null.
  final double? weight;

  /// For a flat nib, the direction in which the line is thinnest, in radians
  /// from the horizontal.
  final double angle;

  /// Changes where a brush or a felt pen is uneven. The same number always
  /// gives the same line.
  final int seed;

  /// A copy with the given values replaced.
  ComicPen copyWith({
    ComicPenKind? kind,
    double? weight,
    double? angle,
    int? seed,
  }) => ComicPen(
    kind: kind ?? this.kind,
    weight: weight ?? this.weight,
    angle: angle ?? this.angle,
    seed: seed ?? this.seed,
  );

  /// Between [a] and [b] at [t].
  static ComicPen lerp(ComicPen a, ComicPen b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return ComicPen(
      kind: t < .5 ? a.kind : b.kind,
      weight: a.weight == null || b.weight == null
          ? (t < .5 ? a.weight : b.weight)
          : ui.lerpDouble(a.weight, b.weight, t),
      angle: ui.lerpDouble(a.angle, b.angle, t)!,
      seed: t < .5 ? a.seed : b.seed,
    );
  }

  /// Draws [path] with this pen, in [color] and [width] wide.
  void paintPath(Canvas canvas, Path path, Color color, double width) {
    if (width <= 0 || color.a == 0) return;
    if (kind == ComicPenKind.technical) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
      return;
    }
    final marks = RawMarks();
    for (final metric in path.computeMetrics()) {
      _contour(marks, metric, width);
    }
    if (color.a >= 1) return marks.paint(canvas, color);
    // Where the line crosses itself it shows no darker.
    canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, color.a));
    marks.paint(canvas, color.withValues(alpha: 1));
    canvas.restore();
  }

  // The pen's share of [width] at [u] (0 to 1 along a contour of [length]) running in [direction].
  double _factor(
    double u,
    double length,
    double direction,
    bool closed,
    double phase,
  ) {
    switch (kind) {
      case ComicPenKind.technical:
        return 1;
      case ComicPenKind.brush:
        final swells = math.max(3, (length / 110).round());
        var f =
            .4 +
            1.05 * (.5 - .5 * math.cos(2 * math.pi * (swells * u + phase)));
        if (!closed) {
          final end = math.min(u, 1 - u) / .15;
          f *= math.max(.25, math.min(1.0, end));
        }
        return f;
      case ComicPenKind.marker:
        return 1.2 + .12 * math.sin(2 * math.pi * (u * length / 23 + phase));
      case ComicPenKind.nib:
        return .25 + 1.25 * math.sin(direction - angle).abs();
    }
  }

  void _contour(RawMarks marks, ui.PathMetric metric, double width) {
    final length = metric.length;
    if (length <= 0) return;
    final closed = metric.isClosed;
    final phase = (seed * 0.618034 + metric.contourIndex * 0.371) % 1;
    final n = math.max(8, (length / 1.0).ceil());
    final points = <Offset>[];
    final normals = <Offset>[];
    final halves = <double>[];
    final angles = <double>[];
    final last = closed ? n - 1 : n;
    for (var i = 0; i <= last; i++) {
      final d = length * i / n;
      final tangent = metric.getTangentForOffset(math.min(d, length));
      if (tangent == null) continue;
      final dir = tangent.vector;
      final angle = math.atan2(dir.dy, dir.dx);
      points.add(tangent.position);
      normals.add(Offset(-dir.dy, dir.dx));
      angles.add(angle);
      halves.add(width * _factor(d / length, length, angle, closed, phase) / 2);
    }
    final count = points.length;
    if (count < 2) return;
    // How far the line turns on its way to each point.
    final turns = Float64List(count);
    for (var i = 0; i < count; i++) {
      if (i == 0 && !closed) continue;
      final from = angles[(i - 1 + count) % count];
      turns[i] = ((angles[i] - from + 3 * math.pi) % (2 * math.pi) - math.pi)
          .abs();
    }
    bool bends(int i) {
      final reach = halves[i].ceil() + 1;
      for (var k = i - reach; k <= i + reach + 1; k++) {
        if (turns[k % count] > .05) return true;
      }
      return false;
    }

    // Round joins where the line turns (a corner), and round ends for an open line. A
    // marker rests now and then, which shows only by a bend.
    for (var i = 0; i < count; i++) {
      if (turns[i] > .2 ||
          !closed && (i == 0 || i == count - 1) ||
          kind == ComicPenKind.marker && i % 6 == 0 && bends(i)) {
        marks.addDot(points[i], halves[i]);
      }
    }
    final kept = _thinned(points, normals, halves);
    marks.addRibbon(
      [for (final i in kept) points[i]],
      [for (final i in kept) normals[i]],
      [for (final i in kept) halves[i]],
      closed: closed,
    );
  }

  // The points a line needs: along a straight side two do, however far apart.
  static List<int> _thinned(
    List<Offset> points,
    List<Offset> normals,
    List<double> halves,
  ) {
    // Where its two edges run: x and y of the one, x and y of the other.
    final edges = Float64List(4 * points.length);
    for (var i = 0; i < points.length; i++) {
      final at = points[i], out = normals[i] * halves[i];
      edges[4 * i] = at.dx + out.dx;
      edges[4 * i + 1] = at.dy + out.dy;
      edges[4 * i + 2] = at.dx - out.dx;
      edges[4 * i + 3] = at.dy - out.dy;
    }
    // Whether both run straight from [a] to [b], to a twentieth of a pixel.
    bool straight(int a, int b) {
      for (var k = 0; k < 4; k++) {
        final from = edges[4 * a + k];
        final step = (edges[4 * b + k] - from) / (b - a);
        for (var i = a + 1; i < b; i++) {
          if ((edges[4 * i + k] - from - step * (i - a)).abs() > .05) {
            return false;
          }
        }
      }
      return true;
    }

    final last = points.length - 1;
    final kept = [0];
    while (kept.last < last) {
      final from = kept.last;
      var step = math.min(64, last - from);
      while (step > 1 && !straight(from, from + step)) {
        step = step * 2 ~/ 3;
      }
      kept.add(from + step);
    }
    return kept;
  }

  @override
  bool operator ==(Object other) =>
      other is ComicPen &&
      other.kind == kind &&
      other.weight == weight &&
      other.angle == angle &&
      other.seed == seed;

  @override
  int get hashCode => Object.hash(kind, weight, angle, seed);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<ComicPenKind>(
          'kind',
          kind,
          defaultValue: ComicPenKind.technical,
        ),
      )
      ..add(DoubleProperty('weight', weight, defaultValue: null))
      ..add(DoubleProperty('angle', angle, defaultValue: -math.pi / 12))
      ..add(IntProperty('seed', seed, defaultValue: 0));
  }
}

/// An outline drawn with a [ComicPen], for a [ShapeDecoration] or the `shape`
/// of a style.
///
/// ```dart
/// DecoratedBox(
///   decoration: ShapeDecoration(
///     shape: ComicPenBorder(
///       border: RoundedRectangleBorder(side: const BorderSide(width: 3), borderRadius: BorderRadius.circular(12)),
///       pen: ComicPen.brush,
///     ),
///   ),
/// )
/// ```
class ComicPenBorder extends OutlinedBorder {
  /// [border] drawn with [pen].
  const ComicPenBorder({required this.border, this.pen = ComicPen.brush})
    : super(side: BorderSide.none);

  /// The outline to draw.
  final OutlinedBorder border;

  /// The pen.
  final ComicPen pen;

  @override
  BorderSide get side => border.side;

  @override
  EdgeInsetsGeometry get dimensions => border.dimensions;

  @override
  ShapeBorder scale(double t) =>
      ComicPenBorder(border: border.scale(t) as OutlinedBorder, pen: pen);

  @override
  ComicPenBorder copyWith({BorderSide? side}) => ComicPenBorder(
    border: border.copyWith(side: side),
    pen: pen,
  );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      border.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      border.getOuterPath(rect, textDirection: textDirection);

  @override
  bool get preferPaintInterior => border.preferPaintInterior;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => border.paintInterior(canvas, rect, paint, textDirection: textDirection);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ComicPenBorder) {
      final shape = ShapeBorder.lerp(a.border, border, t);
      return shape is OutlinedBorder
          ? ComicPenBorder(border: shape, pen: ComicPen.lerp(a.pen, pen, t))
          : shape;
    }
    final shape = ShapeBorder.lerp(a, border, t);
    return shape is OutlinedBorder
        ? ComicPenBorder(border: shape, pen: pen)
        : shape;
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ComicPenBorder) {
      final shape = ShapeBorder.lerp(border, b.border, t);
      return shape is OutlinedBorder
          ? ComicPenBorder(border: shape, pen: ComicPen.lerp(pen, b.pen, t))
          : shape;
    }
    final shape = ShapeBorder.lerp(border, b, t);
    return shape is OutlinedBorder
        ? ComicPenBorder(border: shape, pen: pen)
        : shape;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final side = border.side;
    if (side.style == BorderStyle.none || side.width <= 0) return;
    if (pen.kind == ComicPenKind.technical) {
      border.paint(canvas, rect, textDirection: textDirection);
      return;
    }
    // The line's middle: inside the outline by half its width for an inside stroke, on it for a centred one.
    final middle = rect.deflate(-side.width * side.strokeAlign / 2);
    pen.paintPath(
      canvas,
      border
          .copyWith(side: BorderSide.none)
          .getOuterPath(middle, textDirection: textDirection),
      side.color,
      side.width,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicPenBorder && other.border == border && other.pen == pen;

  @override
  int get hashCode => Object.hash(border, pen);

  @override
  String toString() => 'ComicPenBorder($border, $pen)';
}

/// The pattern that Comic uses for lighter areas: dots, lines, scattered dots
/// or none.
///
/// Set it as [ComicThemeData.screen]. An area is as dark with one pattern as
/// with another.
///
/// ```dart
/// final manga = ComicThemeData(screen: const ComicDots(pitch: 5, radius: 1.2));
/// final noir = ComicThemeData(screen: const ComicCrosshatch());
/// ```
@immutable
sealed class ComicScreen with Diagnosticable {
  const ComicScreen();

  /// No pattern: an even, lighter colour.
  static const ComicScreen flat = ComicFlatScreen();

  /// Fills [rect] with the pattern in [color].
  ///
  /// The other values describe the area in Comic's own dots, and every pattern
  /// makes it as dark: dots of [radius], [pitch] apart. [dpr] is the device's
  /// pixel ratio.
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  });

  /// Fills [area] as [paint] does.
  void paintPath(
    Canvas canvas,
    Path area,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) {
    canvas
      ..save()
      ..clipPath(area);
    paint(
      canvas,
      area.getBounds(),
      color,
      dpr: dpr,
      pitch: pitch,
      radius: radius,
      staggered: staggered,
      rowFactor: rowFactor,
    );
    canvas.restore();
  }

  /// How much of an area dots of [radius] cover, from 0 to 1.
  static double coverage(double pitch, double radius, double rowFactor) =>
      math.min(
        .95,
        math.pi * radius * radius / math.max(1e-6, pitch * pitch * rowFactor),
      );

  /// Between [a] and [b] at [t].
  static ComicScreen lerp(ComicScreen a, ComicScreen b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return switch ((a, b)) {
      (final ComicDots x, final ComicDots y) => ComicDots(
        pitch: ui.lerpDouble(x.pitch, y.pitch, t)!,
        radius: ui.lerpDouble(x.radius, y.radius, t)!,
        staggered: t < .5 ? x.staggered : y.staggered,
      ),
      (final ComicLines x, final ComicLines y) => ComicLines(
        pitch: ui.lerpDouble(x.pitch, y.pitch, t)!,
        angle: ui.lerpDouble(x.angle, y.angle, t)!,
        weight: x.weight == null || y.weight == null
            ? (t < .5 ? x.weight : y.weight)
            : ui.lerpDouble(x.weight, y.weight, t),
      ),
      (final ComicCrosshatch x, final ComicCrosshatch y) => ComicCrosshatch(
        pitch: ui.lerpDouble(x.pitch, y.pitch, t)!,
        angle: ui.lerpDouble(x.angle, y.angle, t)!,
        weight: x.weight == null || y.weight == null
            ? (t < .5 ? x.weight : y.weight)
            : ui.lerpDouble(x.weight, y.weight, t),
      ),
      _ => t < .5 ? a : b,
    };
  }
}

/// Dots. This is Comic's own pattern.
class ComicDots extends ComicScreen {
  /// Dots of [radius], [pitch] apart.
  const ComicDots({this.pitch = 9, this.radius = 2.2, this.staggered = true});

  /// The distance between the dots on a panel, 9 in Comic's own. Smaller areas
  /// have finer dots.
  final double pitch;

  /// The radius of the dots on a panel, 2.2 in Comic's own.
  final double radius;

  /// Whether every second row is moved by half of [pitch].
  final bool staggered;

  @override
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) => ComicScreenGrid(
    pitch * (this.pitch / 9),
    radius * (this.radius / 2.2),
    dpr,
    staggered: staggered && this.staggered,
    rowFactor: rowFactor,
  ).paint(canvas, rect, color);

  @override
  bool operator ==(Object other) =>
      other is ComicDots &&
      other.pitch == pitch &&
      other.radius == radius &&
      other.staggered == staggered;

  @override
  int get hashCode => Object.hash(ComicDots, pitch, radius, staggered);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('pitch', pitch, defaultValue: 9))
      ..add(DoubleProperty('radius', radius, defaultValue: 2.2))
      ..add(
        FlagProperty(
          'staggered',
          value: staggered,
          ifFalse: 'staggered: false',
        ),
      );
  }
}

/// Parallel lines.
class ComicLines extends ComicScreen {
  /// Lines [pitch] apart at [angle].
  const ComicLines({this.pitch = 6, this.angle = math.pi / 4, this.weight});

  /// The distance between the lines on a panel. Smaller areas have finer lines.
  final double pitch;

  /// The angle from the horizontal, in radians.
  final double angle;

  /// The width of the lines; null chooses it for each area.
  final double? weight;

  @override
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) {
    final step = pitch * this.pitch / 9;
    final w = weight ?? ComicScreen.coverage(pitch, radius, rowFactor) * step;
    RawPattern(
      kind: RawPatternKind.lines,
      color: color,
      pitch: step,
      angle: angle,
      weight: math.min(w, step),
    ).paint(canvas, Path()..addRect(rect));
  }

  @override
  bool operator ==(Object other) =>
      other is ComicLines &&
      other.pitch == pitch &&
      other.angle == angle &&
      other.weight == weight;

  @override
  int get hashCode => Object.hash(ComicLines, pitch, angle, weight);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('pitch', pitch, defaultValue: 6))
      ..add(DoubleProperty('angle', angle, defaultValue: math.pi / 4))
      ..add(DoubleProperty('weight', weight, defaultValue: null));
  }
}

/// Two sets of lines that cross at a right angle.
class ComicCrosshatch extends ComicScreen {
  /// Lines [pitch] apart at [angle], and the same across them.
  const ComicCrosshatch({
    this.pitch = 7,
    this.angle = math.pi / 4,
    this.weight,
  });

  /// The distance between the lines on a panel.
  final double pitch;

  /// The angle of the first set from the horizontal, in radians.
  final double angle;

  /// The width of the lines; null chooses it for each area.
  final double? weight;

  @override
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) {
    final step = pitch * this.pitch / 9;
    final c = ComicScreen.coverage(pitch, radius, rowFactor);
    // Two sets cover 1 - (1 - f)^2 of the ground: each set's share for the tone asked.
    final w = weight ?? (1 - math.sqrt(1 - c)) * step;
    RawPattern(
      kind: RawPatternKind.crosshatch,
      color: color,
      pitch: step,
      angle: angle,
      weight: math.min(w, step),
    ).paint(canvas, Path()..addRect(rect));
  }

  @override
  bool operator ==(Object other) =>
      other is ComicCrosshatch &&
      other.pitch == pitch &&
      other.angle == angle &&
      other.weight == weight;

  @override
  int get hashCode => Object.hash(ComicCrosshatch, pitch, angle, weight);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('pitch', pitch, defaultValue: 7))
      ..add(DoubleProperty('angle', angle, defaultValue: math.pi / 4))
      ..add(DoubleProperty('weight', weight, defaultValue: null));
  }
}

/// Scattered dots.
class ComicStipple extends ComicScreen {
  /// Dots of [radius].
  const ComicStipple({this.radius = 1.1, this.seed = 0});

  /// The radius of the dots.
  final double radius;

  /// Changes where the dots are. The same number always gives the same dots.
  final int seed;

  @override
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) {
    if (rect.isEmpty || color.a == 0) return;
    final c = ComicScreen.coverage(pitch, radius, rowFactor);
    // A piece as wide as a phone's card, repeated, or a small one for a cell of a
    // heatmap.
    final side = rect.longestSide <= 96 ? 96.0 : 384.0;
    final count = (c * side * side / (math.pi * this.radius * this.radius))
        .round();
    canvas
      ..save()
      ..translate(rect.left, rect.top)
      ..drawRect(
        Offset.zero & rect.size,
        Paint()
          ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn)
          ..shader = tileShader(
            (this, count, side),
            size: Size.square(side),
            pixelRatio: dpr,
            draw: (canvas) {
              final random = math.Random(seed);
              final dot = Paint()..color = const Color(0xFFFFFFFF);
              final seen = canvas.getLocalClipBounds().inflate(this.radius);
              for (var i = 0; i < count; i++) {
                final at =
                    Offset(random.nextDouble(), random.nextDouble()) * side;
                if (seen.contains(at)) canvas.drawCircle(at, this.radius, dot);
              }
            },
          ),
      )
      ..restore();
  }

  @override
  bool operator ==(Object other) =>
      other is ComicStipple && other.radius == radius && other.seed == seed;

  @override
  int get hashCode => Object.hash(ComicStipple, radius, seed);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('radius', radius, defaultValue: 1.1))
      ..add(IntProperty('seed', seed, defaultValue: 0));
  }
}

/// An even colour without a pattern. Use it as [ComicScreen.flat].
class ComicFlatScreen extends ComicScreen {
  /// An even colour.
  const ComicFlatScreen();

  @override
  void paint(
    Canvas canvas,
    Rect rect,
    Color color, {
    double dpr = 1,
    double pitch = 9,
    double radius = 2.2,
    bool staggered = true,
    double rowFactor = .5,
  }) {
    if (rect.isEmpty || color.a == 0) return;
    canvas.drawRect(
      rect,
      Paint()
        ..color = color.withValues(
          alpha: color.a * ComicScreen.coverage(pitch, radius, rowFactor),
        ),
    );
  }

  @override
  bool operator ==(Object other) => other is ComicFlatScreen;

  @override
  int get hashCode => (ComicFlatScreen).hashCode;
}

/// The print under a component, which is its solid shadow: where it falls, how
/// deep, and in which colour.
///
/// Set it as [ComicThemeData.print].
///
/// ```dart
/// final pulp = ComicThemeData(print: const ComicPrint(depth: 1.4, misregister: Offset(1.5, -1)));
/// ```
@immutable
class ComicPrint with Diagnosticable {
  /// Creates a [ComicPrint].
  const ComicPrint({
    this.toward = AlignmentDirectional.bottomEnd,
    this.depth,
    this.plate,
    this.misregister = Offset.zero,
    this.focusColor,
  });

  /// The direction in which the print falls: down and to the end by default.
  final AlignmentDirectional toward;

  /// How deep it is, as a multiple of Comic's own; that of the theme's shapes
  /// when null, and 0 for none.
  final double? depth;

  /// Its colour; `ComicColors.darkModeLine` when null.
  final Color? plate;

  /// How far the colour of a component is moved from its outline, as in a badly
  /// printed comic, in logical pixels.
  final Offset misregister;

  /// The colour of the print of a component with the keyboard focus; when null,
  /// one that shows on the page.
  final Color? focusColor;

  /// How far a print of depth [amount] is moved, in [direction].
  Offset step(double amount, TextDirection direction) => Offset(
    toward.start * amount * (direction == TextDirection.rtl ? -1 : 1),
    toward.y * amount,
  );

  /// A copy with the given values replaced.
  ComicPrint copyWith({
    AlignmentDirectional? toward,
    double? depth,
    Color? plate,
    Offset? misregister,
    Color? focusColor,
  }) => ComicPrint(
    toward: toward ?? this.toward,
    depth: depth ?? this.depth,
    plate: plate ?? this.plate,
    misregister: misregister ?? this.misregister,
    focusColor: focusColor ?? this.focusColor,
  );

  /// Between [a] and [b].
  static ComicPrint lerp(ComicPrint a, ComicPrint b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return ComicPrint(
      toward: AlignmentDirectional.lerp(a.toward, b.toward, t)!,
      depth: a.depth == null || b.depth == null
          ? (t < .5 ? a.depth : b.depth)
          : ui.lerpDouble(a.depth, b.depth, t),
      plate: Color.lerp(a.plate, b.plate, t),
      misregister: Offset.lerp(a.misregister, b.misregister, t)!,
      focusColor: Color.lerp(a.focusColor, b.focusColor, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicPrint &&
      other.toward == toward &&
      other.depth == depth &&
      other.plate == plate &&
      other.misregister == misregister &&
      other.focusColor == focusColor;

  @override
  int get hashCode =>
      Object.hash(toward, depth, plate, misregister, focusColor);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<AlignmentDirectional>(
          'toward',
          toward,
          defaultValue: AlignmentDirectional.bottomEnd,
        ),
      )
      ..add(DoubleProperty('depth', depth, defaultValue: null))
      ..add(ColorProperty('plate', plate, defaultValue: null))
      ..add(
        DiagnosticsProperty<Offset>(
          'misregister',
          misregister,
          defaultValue: Offset.zero,
        ),
      )
      ..add(ColorProperty('focusColor', focusColor, defaultValue: null));
  }
}

/// How a component shows the keyboard focus.
enum ComicFocusForm {
  /// It rises off its print. This is Comic's own.
  pop,

  /// It gets a ring.
  ring,
}

/// [decoration] with its outline drawn by [pen] and its colour moved by
/// [misregister].
Decoration comicPenDecoration(
  Decoration decoration,
  ComicPen pen,
  Offset misregister,
  TextDirection direction,
) {
  if (decoration is! ShapeDecoration) return decoration;
  final shape = decoration.shape;
  final penned =
      pen.kind != ComicPenKind.technical &&
      shape is OutlinedBorder &&
      shape is! ComicPenBorder &&
      shape.side.style != BorderStyle.none &&
      shape.side.width > 0;
  if (!penned && misregister == Offset.zero) return decoration;
  final inked = penned
      ? ShapeDecoration(
          color: decoration.color,
          gradient: decoration.gradient,
          image: decoration.image,
          shadows: decoration.shadows,
          shape: ComicPenBorder(border: shape, pen: pen),
        )
      : decoration;
  if (misregister == Offset.zero ||
      (decoration.color == null && decoration.gradient == null)) {
    return inked;
  }
  return _Misregistered(
    inked,
    Offset(
      direction == TextDirection.rtl ? -misregister.dx : misregister.dx,
      misregister.dy,
    ),
  );
}

// A shape decoration whose colour plate stands [slip] off its line: the fill painted shifted, the rim where it was.
class _Misregistered extends Decoration {
  const _Misregistered(this.decoration, this.slip);
  final ShapeDecoration decoration;
  final Offset slip;

  @override
  EdgeInsetsGeometry get padding => decoration.padding;

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) =>
      decoration.hitTest(size, position, textDirection: textDirection);

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _MisregisteredPainter(this, onChanged);

  @override
  bool operator ==(Object other) =>
      other is _Misregistered &&
      other.decoration == decoration &&
      other.slip == slip;

  @override
  int get hashCode => Object.hash(decoration, slip);
}

class _MisregisteredPainter extends BoxPainter {
  _MisregisteredPainter(this._d, super.onChanged)
    : _fill = ShapeDecoration(
        color: _d.decoration.color,
        gradient: _d.decoration.gradient,
        image: _d.decoration.image,
        shadows: _d.decoration.shadows,
        shape: (_d.decoration.shape is OutlinedBorder)
            ? (_d.decoration.shape as OutlinedBorder).copyWith(
                side: BorderSide.none,
              )
            : _d.decoration.shape,
      ).createBoxPainter(onChanged);
  final _Misregistered _d;
  final BoxPainter _fill;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    _fill.paint(canvas, offset + _d.slip, configuration);
    final size = configuration.size;
    if (size == null) return;
    _d.decoration.shape.paint(
      canvas,
      offset & size,
      textDirection: configuration.textDirection,
    );
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }
}
