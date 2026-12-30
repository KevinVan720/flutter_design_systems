/// The shapes of a design system: corner styles ([RawCornerStyle],
/// [RawCornerBorder]), its corner sizes ([RawCornerScale]), and a theme's
/// shapes together ([RawShapeScheme]).
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The shape of the corners of a [RawCornerBorder].
///
/// {@category Shapes & painting}
enum RawCornerStyle {
  /// Round, as in [RoundedRectangleBorder].
  round,

  /// Round and smoother where it meets the sides, as in iOS.
  continuous,

  /// Cut off in a straight line, as in [BeveledRectangleBorder].
  bevel,

  /// A square cut out of the corner.
  notch,

  /// Steps, like stairs, for a pixel style. A larger radius has more steps.
  step,

  /// Round, but curved inwards.
  concave,
}

// A cubic from $1 to $4, $2 and $3 its control points.
typedef _Cubic = (Offset, Offset, Offset, Offset);

// Each corner's fullness, start and end as the text runs: top start, top
// end, bottom start, bottom end. 1: half the shorter side; 0: its radius;
// between, lerping from one to the other.
typedef _Fullness = (double, double, double, double);

const _Fullness _noneFull = (0.0, 0.0, 0.0, 0.0);
const _Fullness _allFull = (1.0, 1.0, 1.0, 1.0);

_Fullness _lerpFullness(_Fullness a, _Fullness b, double t) => (
  a.$1 + (b.$1 - a.$1) * t,
  a.$2 + (b.$2 - a.$2) * t,
  a.$3 + (b.$3 - a.$3) * t,
  a.$4 + (b.$4 - a.$4) * t,
);

// A corner's radius [r] once its sides move [d] in (out when negative), so
// the new corner runs parallel to the old: a round corner keeps its centre
// (the radius less the inset); a chamfer at 45° keeps its distance (2 − √2
// of the inset off); a notch's or a stair's legs move with the sides (the
// same radius). A scoop's parallel is a circle d larger round the old
// corner, which no scoop round the new corner follows: the new one meets the
// sides where that circle does, √(r² + 2rd) − d from the corner, a little
// under r either way (past an outset of half the radius, where that circle
// leaves the sides, it goes on growing with the outset).
//
// Further out than its radius, a corner keeps a part of that alone
// ([_shareOutside]), but for one at an [end] that is round all across.
double _concentric(
  RawCornerStyle style,
  double r,
  double d, {
  bool end = false,
}) {
  final to = switch (style) {
    RawCornerStyle.round || RawCornerStyle.continuous => r - d,
    RawCornerStyle.bevel => r - (2 - math.sqrt2) * d,
    RawCornerStyle.notch || RawCornerStyle.step => r,
    RawCornerStyle.concave => math.sqrt(math.max(r * r + 2 * r * d, 0)) - d,
  };
  return d < 0 && !end ? r + (to - r) * _shareOutside(r, -d) : to;
}

// Which corners of a [box] with the corners [r] (top left, top right, bottom right,
// bottom left) stand at a side they take up whole: the round ends of a bar or a dot,
// however thin it is. A line round one is round there too.
List<bool> _atRoundEnd(Rect box, List<Radius> r) {
  bool whole(double a, double b, double side) =>
      a > 0 && b > 0 && a + b > side - .01;
  final left = whole(r[0].y, r[3].y, box.height);
  final right = whole(r[1].y, r[2].y, box.height);
  final top = whole(r[0].x, r[1].x, box.width);
  final bottom = whole(r[3].x, r[2].x, box.width);
  return [left || top, right || top, right || bottom, left || bottom];
}

// How much of its way outwards a corner of [r] takes at a distance of [d]: all of
// it from r = d on, none at 0 and no jump between, as browsers round the shadow of
// a box that has a spread. A line round a square corner is square, and round a
// nearly square one nearly square.
double _shareOutside(double r, double d) {
  if (r >= d) return 1;
  final short = r / d - 1;
  return 1 + short * short * short;
}

// Every corner style as this many cubics, for a morph between two styles.
const int _morphPieces = 8;

_Cubic _line(Offset a, Offset b) =>
    (a, Offset.lerp(a, b, 1 / 3)!, Offset.lerp(a, b, 2 / 3)!, b);

// A quarter turn of an arc, [at] its point and [tangent] its derivative at
// an angle, as [pieces] cubics.
List<_Cubic> _arc(
  Offset Function(double angle) at,
  Offset Function(double angle) tangent,
  int pieces,
) {
  final step = math.pi / 2 / pieces;
  final k = 4 / 3 * math.tan(step / 4);
  return [
    for (var i = 0; i < pieces; i++)
      (
        at(i * step),
        at(i * step) + tangent(i * step) * k,
        at((i + 1) * step) - tangent((i + 1) * step) * k,
        at((i + 1) * step),
      ),
  ];
}

// The steps a stair takes across a corner [extent] long.
int _steps(double extent) {
  final n = extent < 8 ? 2 : (extent <= 16 ? 3 : 4);
  return math.min(n, math.max(1, extent.floor()));
}

// One corner from (1, 0) to (0, 1) in its unit square, the corner point at
// the origin: s runs along the side the outline arrives on ([ea] long), t
// along the side it leaves on ([eb] long).
List<_Cubic> _corner(RawCornerStyle style, double ea, double eb) {
  switch (style) {
    case RawCornerStyle.round:
      return _arc(
        (a) => Offset(1 - math.sin(a), 1 - math.cos(a)),
        (a) => Offset(-math.cos(a), math.sin(a)),
        2,
      );
    case RawCornerStyle.concave:
      return _arc(
        (a) => Offset(math.cos(a), math.sin(a)),
        (a) => Offset(-math.sin(a), math.cos(a)),
        2,
      );
    case RawCornerStyle.continuous:
      // Each half's handles lie on its side, so the curvature is 0 where it
      // leaves the side; the halves meet on the diagonal, tangent.
      const m = 0.22;
      return const [
        (Offset(1, 0), Offset(0.72, 0), Offset(2 * m, 0), Offset(m, m)),
        (Offset(m, m), Offset(0, 2 * m), Offset(0, 0.72), Offset(0, 1)),
      ];
    case RawCornerStyle.bevel:
      return [_line(const Offset(1, 0), const Offset(0, 1))];
    case RawCornerStyle.notch:
      return [
        _line(const Offset(1, 0), const Offset(1, 1)),
        _line(const Offset(1, 1), const Offset(0, 1)),
      ];
    case RawCornerStyle.step:
      final n = _steps(math.max(ea, eb));
      // Inner positions on whole pixels from the corner; the ends stay on
      // the sides.
      double snap(double f, double extent) => f <= 0 || f >= 1 || extent < 1
          ? f
          : (extent * f).roundToDouble() / extent;
      final points = <Offset>[const Offset(1, 0)];
      for (var k = 1; k <= n; k++) {
        final t = snap(k / n, eb);
        points
          ..add(Offset(snap(1 - (k - 1) / n, ea), t))
          ..add(Offset(snap(1 - k / n, ea), t));
      }
      return [
        for (var i = 0; i < points.length - 1; i++)
          _line(points[i], points[i + 1]),
      ];
  }
}

(_Cubic, _Cubic) _split(_Cubic c) {
  final (p0, p1, p2, p3) = c;
  final a = (p0 + p1) / 2, b = (p1 + p2) / 2, d = (p2 + p3) / 2;
  final ab = (a + b) / 2, bd = (b + d) / 2;
  final mid = (ab + bd) / 2;
  return ((p0, a, ab, mid), (mid, bd, d, p3));
}

// [cubics] as [_morphPieces] cubics drawing the same curve: the longest
// split in half until there are as many.
List<_Cubic> _resample(List<_Cubic> cubics) {
  final out = [...cubics];
  while (out.length < _morphPieces) {
    var at = 0;
    var longest = -1.0;
    for (var i = 0; i < out.length; i++) {
      final chord = (out[i].$4 - out[i].$1).distance;
      if (chord > longest + 1e-9) {
        longest = chord;
        at = i;
      }
    }
    final (a, b) = _split(out[at]);
    out
      ..removeAt(at)
      ..insertAll(at, [a, b]);
  }
  return out;
}

// A corner between styles, [weights] each style's share.
List<_Cubic> _mixed(List<double> weights, double ea, double eb) {
  var sum = List<_Cubic>.filled(_morphPieces, (
    Offset.zero,
    Offset.zero,
    Offset.zero,
    Offset.zero,
  ));
  for (final style in RawCornerStyle.values) {
    final w = weights[style.index];
    if (w == 0) continue;
    final c = _resample(_corner(style, ea, eb));
    sum = [
      for (var i = 0; i < _morphPieces; i++)
        (
          sum[i].$1 + c[i].$1 * w,
          sum[i].$2 + c[i].$2 * w,
          sum[i].$3 + c[i].$3 * w,
          sum[i].$4 + c[i].$4 * w,
        ),
    ];
  }
  return sum;
}

List<double> _oneHot(RawCornerStyle style) => [
  for (final s in RawCornerStyle.values) s == style ? 1.0 : 0.0,
];

List<double> _lerpWeights(List<double> a, List<double> b, double t) => [
  for (var i = 0; i < a.length; i++) a[i] + (b[i] - a[i]) * t,
];

// The style with the largest share.
RawCornerStyle _dominant(List<double> weights) {
  var at = 0;
  for (var i = 1; i < weights.length; i++) {
    if (weights[i] > weights[at]) at = i;
  }
  return RawCornerStyle.values[at];
}

// [weights] when it mixes styles, null when one style has it all.
List<double>? _mixOrNull(List<double> weights) {
  final top = _dominant(weights).index;
  for (var i = 0; i < weights.length; i++) {
    if ((weights[i] - (i == top ? 1 : 0)).abs() > 1e-9) return weights;
  }
  return null;
}

/// A different [RawCornerStyle] for some corners of a [RawCornerBorder]. Start
/// and end follow the reading direction.
///
/// ```dart
/// const RawCornerStyles(
///   topStart: RawCornerStyle.bevel,
///   bottomEnd: RawCornerStyle.notch,
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawCornerStyles with Diagnosticable {
  /// Styles for some corners; a corner that is null uses
  /// [RawCornerBorder.style].
  const RawCornerStyles({
    this.topStart,
    this.topEnd,
    this.bottomStart,
    this.bottomEnd,
  });

  /// The top corner at the start, on the left in left-to-right languages.
  final RawCornerStyle? topStart;

  /// The top corner at the end.
  final RawCornerStyle? topEnd;

  /// The bottom corner at the start.
  final RawCornerStyle? bottomStart;

  /// The bottom corner at the end.
  final RawCornerStyle? bottomEnd;

  // Top start, top end, bottom start, bottom end.
  List<RawCornerStyle?> get _all => [topStart, topEnd, bottomStart, bottomEnd];

  /// Whether all corners are null.
  bool get isEmpty => _all.every((s) => s == null);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawCornerStyles &&
          other.topStart == topStart &&
          other.topEnd == topEnd &&
          other.bottomStart == bottomStart &&
          other.bottomEnd == bottomEnd;

  @override
  int get hashCode => Object.hash(topStart, topEnd, bottomStart, bottomEnd);

  @override
  String toStringShort() {
    final given = [
      for (final (name, style) in [
        ('topStart', topStart),
        ('topEnd', topEnd),
        ('bottomStart', bottomStart),
        ('bottomEnd', bottomEnd),
      ])
        if (style != null) '$name: ${style.name}',
    ];
    return '${objectRuntimeType(this, 'RawCornerStyles')}(${given.join(', ')})';
  }

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) =>
      toStringShort();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<RawCornerStyle>('topStart', topStart, defaultValue: null),
      )
      ..add(EnumProperty<RawCornerStyle>('topEnd', topEnd, defaultValue: null))
      ..add(
        EnumProperty<RawCornerStyle>(
          'bottomStart',
          bottomStart,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCornerStyle>(
          'bottomEnd',
          bottomEnd,
          defaultValue: null,
        ),
      );
  }
}

/// A rectangle whose corners are round, cut off, stepped or of another
/// [RawCornerStyle].
///
/// Use it like any other [OutlinedBorder]. It can animate from one style to
/// another, and from and to Flutter's [RoundedRectangleBorder],
/// [RoundedSuperellipseBorder], [BeveledRectangleBorder] and [StadiumBorder].
///
/// ```dart
/// const DecoratedBox(
///   decoration: ShapeDecoration(
///     color: Color(0xFFE8E8EE),
///     shape: RawCornerBorder(
///       style: RawCornerStyle.bevel,
///       borderRadius: BorderRadius.all(Radius.circular(12)),
///     ),
///   ),
///   child: SizedBox(width: 120, height: 48),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawCornerBorder extends OutlinedBorder {
  /// A border with the same [style] on every corner, except for those in
  /// [styles]. With [full], the short sides are completely round, up to
  /// [maxRadius].
  const RawCornerBorder({
    super.side,
    this.style = RawCornerStyle.round,
    this.styles,
    this.borderRadius = BorderRadius.zero,
    bool full = false,
    this.maxRadius,
  }) : _fullness = full ? _allFull : _noneFull,
       _mix = null,
       _cornerMix = null,
       _inset = null,
       _floor = 0,
       assert(maxRadius == null || maxRadius >= 0);

  const RawCornerBorder._raw({
    required super.side,
    required this.style,
    this.styles,
    required this.borderRadius,
    required this._fullness,
    required this.maxRadius,
    required this._mix,
    this._cornerMix,
    required this._inset,
    required this._floor,
  });

  /// The style of the corners that aren't in [styles].
  final RawCornerStyle style;

  /// The style of single corners; null uses [style] for all.
  final RawCornerStyles? styles;

  /// The radius of the corners.
  final BorderRadiusGeometry borderRadius;

  /// The largest radius if the border is [full]; null for no limit.
  final double? maxRadius;

  // Each corner's: 1, half the shorter side (all four: a stadium); 0, its
  // [borderRadius]; between, lerping from one to the other.
  final _Fullness _fullness;

  // Each style's share while lerping between styles; null: [style] alone.
  final List<double>? _mix;

  // Each corner's shares (top start, top end, bottom start, bottom end)
  // while lerping between borders whose corners differ; null: each corner's
  // own style, or [_mix].
  final List<List<double>>? _cornerMix;

  // The concentric inset from the border this one was made from (inset).
  final EdgeInsetsGeometry? _inset;

  // The least an inset corner shrinks to.
  final double _floor;

  /// Whether the short sides are completely round, as in a [StadiumBorder].
  bool get full =>
      _fullness.$1 >= 1 &&
      _fullness.$2 >= 1 &&
      _fullness.$3 >= 1 &&
      _fullness.$4 >= 1;

  List<double> get _weights => _mix ?? _oneHot(style);

  // Whether a corner differs from the others in style.
  bool get _perCorner => _cornerMix != null || !(styles?.isEmpty ?? true);

  // Corner [c]'s shares: top start, top end, bottom start, bottom end.
  List<double> _weightsAt(int c) {
    if (_cornerMix case final mix?) return mix[c];
    if (styles?._all[c] case final own?) return _oneHot(own);
    return _weights;
  }

  bool get _roundOnly =>
      _mix == null &&
      _cornerMix == null &&
      style == RawCornerStyle.round &&
      (styles?._all.every((s) => s == null || s == RawCornerStyle.round) ??
          true);

  /// The border for something [by] further in, with corners that fit inside
  /// this one.
  ///
  /// A corner doesn't become smaller than [floor], unless it is already.
  ///
  /// ```dart
  /// const RawCornerBorder(full: true).inset(const EdgeInsets.all(3))
  /// ```
  RawCornerBorder inset(EdgeInsetsGeometry by, {double floor = 0}) {
    assert(floor >= 0);
    return RawCornerBorder._raw(
      side: side,
      style: style,
      styles: styles,
      borderRadius: borderRadius,
      fullness: _fullness,
      maxRadius: maxRadius,
      mix: _mix,
      cornerMix: _cornerMix,
      inset: (_inset ?? EdgeInsets.zero).add(by),
      floor: math.max(_floor, floor),
    );
  }

  /// The border for something [by] further out, such as a focus ring, with
  /// corners that fit round this one.
  RawCornerBorder outset(EdgeInsetsGeometry by) => inset(by * -1);

  /// The corner radius of a line that runs [by] outside a corner of [radius],
  /// such as a focus ring. A square corner stays square, and a small radius
  /// grows less than [by].
  ///
  /// Use [outset] for a [RawCornerBorder] and [outsetRRect] for an [RRect];
  /// they also keep the ends of a thin bar round.
  static double outsetRadius(double radius, double by) => radius <= 0
      ? 0
      : by <= 0
      ? math.max(0, radius + by)
      : radius + by * _shareOutside(radius, by);

  /// Makes [rrect] larger by [by] on every side, with corners that fit round it
  /// ([outsetRadius]). [RRect.inflate] would make square corners round.
  static RRect outsetRRect(RRect rrect, double by) {
    final corners = [
      rrect.tlRadius,
      rrect.trRadius,
      rrect.brRadius,
      rrect.blRadius,
    ];
    final ends = _atRoundEnd(rrect.outerRect, corners);
    Radius out(int c) => by > 0 && ends[c]
        ? corners[c] + Radius.circular(by)
        : Radius.elliptical(
            outsetRadius(corners[c].x, by),
            outsetRadius(corners[c].y, by),
          );
    return RRect.fromRectAndCorners(
      rrect.outerRect.inflate(by),
      topLeft: out(0),
      topRight: out(1),
      bottomRight: out(2),
      bottomLeft: out(3),
    );
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  RawCornerBorder scale(double t) => RawCornerBorder._raw(
    side: side.scale(t),
    style: style,
    styles: styles,
    borderRadius: borderRadius * t,
    fullness: _fullness,
    maxRadius: maxRadius == null ? null : maxRadius! * t,
    mix: _mix,
    cornerMix: _cornerMix,
    inset: _inset == null ? null : _inset * t,
    floor: _floor * t,
  );

  @override
  RawCornerBorder copyWith({
    BorderSide? side,
    RawCornerStyle? style,
    RawCornerStyles? styles,
    BorderRadiusGeometry? borderRadius,
    bool? full,
    double? maxRadius,
  }) => RawCornerBorder._raw(
    side: side ?? this.side,
    style: style ?? this.style,
    styles: styles ?? this.styles,
    borderRadius: borderRadius ?? this.borderRadius,
    fullness: full == null ? _fullness : (full ? _allFull : _noneFull),
    maxRadius: maxRadius ?? this.maxRadius,
    mix: style == null ? _mix : null,
    cornerMix: style == null && styles == null ? _cornerMix : null,
    inset: _inset,
    floor: _floor,
  );

  /// [s] as a [RawCornerBorder], if it is one or can be changed to one without
  /// looking different; null for other borders.
  ///
  /// ```dart
  /// RawCornerBorder.maybeFrom(
  ///   const RoundedRectangleBorder(
  ///     borderRadius: BorderRadius.all(Radius.circular(12)),
  ///   ),
  /// )?.inset(const EdgeInsets.all(3))
  /// ```
  static RawCornerBorder? maybeFrom(ShapeBorder? s) => switch (s) {
    RawCornerBorder() => s,
    RoundedRectangleBorder(:final side, :final borderRadius) => RawCornerBorder(
      side: side,
      borderRadius: borderRadius,
    ),
    RoundedSuperellipseBorder(:final side, :final borderRadius) =>
      RawCornerBorder(
        side: side,
        style: RawCornerStyle.continuous,
        borderRadius: borderRadius,
      ),
    BeveledRectangleBorder(:final side, :final borderRadius) => RawCornerBorder(
      side: side,
      style: RawCornerStyle.bevel,
      borderRadius: borderRadius,
    ),
    StadiumBorder(:final side) => RawCornerBorder(side: side, full: true),
    _ => null,
  };

  /// The rounded rectangle that [s] draws in [rect]; null if it draws another
  /// shape. A rounded rectangle is faster to paint than a path.
  ///
  /// ```dart
  /// RawCornerBorder.maybeRRect(
  ///   const StadiumBorder(),
  ///   const Rect.fromLTWH(0, 0, 120, 40),
  /// )
  /// ```
  static RRect? maybeRRect(
    ShapeBorder? s,
    Rect rect, {
    TextDirection? textDirection,
  }) {
    if (s == null || rect.isEmpty || !rect.isFinite) return null;
    if (maybeFrom(s) case final corners?) {
      return corners._roundOnly ? corners._rrect(rect, textDirection, 0) : null;
    }
    // Flutter's others are known not to be; a border of an app's own is measured.
    if (s is RoundedSuperellipseBorder || s is StarBorder) return null;
    final key = (s, rect.size, textDirection);
    final RRect? found;
    if (_measured.containsKey(key)) {
      found = _measured.remove(key);
    } else {
      found = _measure(
        s.getOuterPath(Offset.zero & rect.size, textDirection: textDirection),
      );
      if (_measured.length >= 64) _measured.remove(_measured.keys.first);
    }
    _measured[key] = found;
    return found?.shift(rect.topLeft);
  }

  static final Map<(ShapeBorder, Size, TextDirection?), RRect?> _measured = {};

  // [path] as a rounded rectangle, by where it lies: a corner's round is read off
  // its diagonal, and points on the round and along the sides prove it, to less
  // than a tenth of a pixel.
  static RRect? _measure(Path path) {
    final box = path.getBounds(), half = box.shortestSide / 2;
    if (box.isEmpty || !box.isFinite || !path.contains(box.center)) return null;
    const near = 0.08;
    final radii = <Radius>[];
    for (final (corner, way) in [
      (box.topLeft, const Offset(1, 1)),
      (box.topRight, const Offset(-1, 1)),
      (box.bottomRight, const Offset(-1, -1)),
      (box.bottomLeft, const Offset(1, -1)),
    ]) {
      var outside = 0.0, inside = half;
      if (!path.contains(corner + way * inside)) return null;
      while (inside - outside > 0.004) {
        final middle = (inside + outside) / 2;
        if (path.contains(corner + way * middle)) {
          inside = middle;
        } else {
          outside = middle;
        }
      }
      // From the corner of the box to the round is .29 of the radius on each side.
      var r = inside < 0.01 ? 0.0 : inside / (1 - math.sqrt1_2);
      if (r > half + 0.1) return null;
      if (half - r < 0.05) r = half;
      for (final turn
          in r == 0 ? const <double>[] : const [0.1, 0.35, 1.2, 1.5]) {
        final on = Offset(math.cos(turn) * way.dx, math.sin(turn) * way.dy);
        final middle = corner + way * r;
        if (!path.contains(middle - on * math.max(0, r - near)) ||
            path.contains(middle - on * (r + near))) {
          return null;
        }
      }
      radii.add(Radius.circular(r));
    }
    final [tl, tr, br, bl] = radii;
    for (final share in const [0.02, 0.25, 0.5, 0.75, 0.98]) {
      double at(double from, double to) => from + (to - from) * share;
      if (!path.contains(
            Offset(at(box.left + tl.x, box.right - tr.x), box.top + near),
          ) ||
          !path.contains(
            Offset(at(box.left + bl.x, box.right - br.x), box.bottom - near),
          ) ||
          !path.contains(
            Offset(box.left + near, at(box.top + tl.y, box.bottom - bl.y)),
          ) ||
          !path.contains(
            Offset(box.right - near, at(box.top + tr.y, box.bottom - br.y)),
          )) {
        return null;
      }
    }
    return RRect.fromRectAndCorners(
      box,
      topLeft: tl,
      topRight: tr,
      bottomRight: br,
      bottomLeft: bl,
    );
  }

  static RawCornerBorder _lerp(RawCornerBorder a, RawCornerBorder b, double t) {
    if (identical(a, b)) return a;
    final weights = _lerpWeights(a._weights, b._weights, t);
    if (a._perCorner || b._perCorner) {
      if (t == 0) return a;
      if (t == 1) return b;
      // Each corner lerps from its style to its style.
      final corners = [
        for (var c = 0; c < 4; c++)
          _lerpWeights(a._weightsAt(c), b._weightsAt(c), t),
      ];
      final settled = corners.every((w) => _mixOrNull(w) == null);
      return RawCornerBorder._raw(
        side: BorderSide.lerp(a.side, b.side, t),
        style: _dominant(weights),
        styles: RawCornerStyles(
          topStart: _dominant(corners[0]),
          topEnd: _dominant(corners[1]),
          bottomStart: _dominant(corners[2]),
          bottomEnd: _dominant(corners[3]),
        ),
        borderRadius: BorderRadiusGeometry.lerp(
          a.borderRadius,
          b.borderRadius,
          t,
        )!,
        fullness: _lerpFullness(a._fullness, b._fullness, t),
        maxRadius: a.maxRadius != null && b.maxRadius != null
            ? lerpDouble(a.maxRadius, b.maxRadius, t)
            : (t < 0.5 ? a.maxRadius : b.maxRadius),
        mix: _mixOrNull(weights),
        cornerMix: settled ? null : corners,
        inset: EdgeInsetsGeometry.lerp(a._inset, b._inset, t),
        floor: lerpDouble(a._floor, b._floor, t)!,
      );
    }
    return RawCornerBorder._raw(
      side: BorderSide.lerp(a.side, b.side, t),
      style: _dominant(weights),
      borderRadius: BorderRadiusGeometry.lerp(
        a.borderRadius,
        b.borderRadius,
        t,
      )!,
      fullness: _lerpFullness(a._fullness, b._fullness, t),
      maxRadius: a.maxRadius != null && b.maxRadius != null
          ? lerpDouble(a.maxRadius, b.maxRadius, t)
          : (t < 0.5 ? a.maxRadius : b.maxRadius),
      mix: _mixOrNull(weights),
      inset: EdgeInsetsGeometry.lerp(a._inset, b._inset, t),
      floor: lerpDouble(a._floor, b._floor, t)!,
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    final from = maybeFrom(a);
    if (from != null) return _lerp(from, this, t);
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    final to = maybeFrom(b);
    if (to != null) return _lerp(this, to, t);
    return super.lerpTo(b, t);
  }

  // The rect drawn and its four corners' radii (top left, top right, bottom
  // right, bottom left) for [rect], [extra] further in on every side (a
  // stroke's centre line; out when negative), concentric.
  // Also each corner's shares in the same order when the corners differ
  // in style (null: [_weights] on all four).
  (Rect, List<Radius>, List<List<double>>?) _resolve(
    Rect rect,
    TextDirection? textDirection,
    double extra,
  ) {
    final r = borderRadius.resolve(textDirection);
    final pending = _inset?.resolve(textDirection) ?? EdgeInsets.zero;
    var box = rect.deflate(extra);
    if (box.width < 0 || box.height < 0) {
      // A line thicker than the part it goes round leaves nothing inside it.
      box = Rect.fromCenter(
        center: box.center,
        width: math.max(0, box.width),
        height: math.max(0, box.height),
      );
    }
    // What this border was given, before [inset] or [outset] moved its sides.
    final part = pending.inflateRect(rect);
    final ends = _atRoundEnd(part, [
      r.topLeft,
      r.topRight,
      r.bottomRight,
      r.bottomLeft,
    ]);
    // Between styles, each style's concentric radius by its share.
    double moved(
      List<double> weights,
      double radius,
      double inset, {
      bool end = false,
    }) {
      var out = 0.0;
      for (final style in RawCornerStyle.values) {
        final w = weights[style.index];
        if (w != 0) out += w * _concentric(style, radius, inset, end: end);
      }
      return out;
    }

    double along(List<double> weights, double radius, double inset, bool end) {
      if (radius <= 0) return 0;
      final to = moved(weights, radius, inset, end: end);
      return math.max(math.max(to, math.min(radius, _floor)), 0);
    }

    final half = math.max(box.shortestSide / 2, 0.0);
    // Whether a full corner makes the part's end round all across.
    final roundEnd =
        maxRadius == null ||
        (maxRadius! > 0 && maxRadius! > part.shortestSide / 2 - .01);
    double fullAlong(List<double> weights, double inset) =>
        maxRadius == null || (roundEnd && inset < 0)
        ? half
        : math.min(half, math.max(moved(weights, maxRadius!, inset), 0.0));
    Radius corner(
      Radius base,
      double dx,
      double dy,
      double fullness,
      List<double> weights,
      bool end,
    ) {
      final own = Radius.elliptical(
        along(weights, base.x, dx, end),
        along(weights, base.y, dy, end),
      );
      fullness = fullness.clamp(0.0, 1.0);
      if (fullness == 0) return own;
      return Radius.lerp(
        own,
        Radius.elliptical(fullAlong(weights, dx), fullAlong(weights, dy)),
        fullness,
      )!;
    }

    // Each corner's fullness, top left first round to bottom left.
    final (ts, te, bs, be) = _fullness;
    assert(
      textDirection != null || (ts == te && te == bs && bs == be),
      'A RawCornerBorder whose corners are not all equally full needs a '
      'text direction: start and end are read from it.',
    );
    final rtl = textDirection == TextDirection.rtl;
    final f = rtl ? [te, ts, bs, be] : [ts, te, be, bs];
    // Each corner's shares, top left first round to bottom left.
    List<List<double>>? styled;
    if (_perCorner) {
      final own = [for (var c = 0; c < 4; c++) _weightsAt(c)];
      assert(
        textDirection != null ||
            (listEquals(own[0], own[1]) && listEquals(own[2], own[3])),
        'A RawCornerBorder whose start and end corners differ in style needs '
        'a text direction: start and end are read from it.',
      );
      styled = rtl
          ? [own[1], own[0], own[2], own[3]]
          : [own[0], own[1], own[3], own[2]];
    }
    final w = styled ?? List.filled(4, _weights);
    final left = pending.left + extra, right = pending.right + extra;
    final top = pending.top + extra, bottom = pending.bottom + extra;
    final radii = [
      corner(r.topLeft, left, top, f[0], w[0], ends[0]),
      corner(r.topRight, right, top, f[1], w[1], ends[1]),
      corner(r.bottomRight, right, bottom, f[2], w[2], ends[2]),
      corner(r.bottomLeft, left, bottom, f[3], w[3], ends[3]),
    ];
    // Corners that would overlap shrink together, as an RRect's do.
    final rrect = RRect.fromRectAndCorners(
      box,
      topLeft: radii[0].clamp(minimum: Radius.zero),
      topRight: radii[1].clamp(minimum: Radius.zero),
      bottomRight: radii[2].clamp(minimum: Radius.zero),
      bottomLeft: radii[3].clamp(minimum: Radius.zero),
    ).scaleRadii();
    return (
      box,
      [rrect.tlRadius, rrect.trRadius, rrect.brRadius, rrect.blRadius],
      styled,
    );
  }

  RRect _rrect(Rect rect, TextDirection? textDirection, double extra) {
    final (box, radii, _) = _resolve(rect, textDirection, extra);
    return RRect.fromRectAndCorners(
      box,
      topLeft: radii[0],
      topRight: radii[1],
      bottomRight: radii[2],
      bottomLeft: radii[3],
    );
  }

  static const List<Offset> _arrive = [
    Offset(0, 1),
    Offset(-1, 0),
    Offset(0, -1),
    Offset(1, 0),
  ];
  static const List<Offset> _leave = [
    Offset(1, 0),
    Offset(0, 1),
    Offset(-1, 0),
    Offset(0, -1),
  ];

  Path _build(Rect box, List<Radius> radii, List<List<double>>? styled) {
    final corners = [
      box.topLeft,
      box.topRight,
      box.bottomRight,
      box.bottomLeft,
    ];
    final path = Path();
    for (var i = 0; i < 4; i++) {
      // The top right and bottom left corners arrive along a horizontal side.
      final ea = i.isOdd ? radii[i].x : radii[i].y;
      final eb = i.isOdd ? radii[i].y : radii[i].x;
      Offset at(Offset p) =>
          corners[i] + _arrive[i] * (p.dx * ea) + _leave[i] * (p.dy * eb);
      final start = at(const Offset(1, 0));
      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }
      // The one style the corner is cut in; null, on its way between two.
      final shares = styled?[i] ?? _mix;
      final own = shares == null
          ? style
          : styled != null && _mixOrNull(shares) == null
          ? _dominant(shares)
          : null;
      final cubics = own == null
          ? _mixed(shares!, ea, eb)
          : _corner(own, ea, eb);
      // A straight cut is written as lines. As curves it is the same outline, but the web's engine then draws a picture
      // of it first for every clip and every fill, again in each frame of a scroll.
      final straight =
          own == RawCornerStyle.bevel ||
          own == RawCornerStyle.notch ||
          own == RawCornerStyle.step;
      for (final (_, p1, p2, p3) in cubics) {
        final c = at(p3);
        if (straight) {
          path.lineTo(c.dx, c.dy);
          continue;
        }
        final a = at(p1), b = at(p2);
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, c.dx, c.dy);
      }
    }
    return path..close();
  }

  static final Expando<Map<(Size, TextDirection?, double), Path>> _paths =
      Expando('RawCornerBorder paths');

  // The outline for [rect], [extra] in; made once per size, direction and
  // inset, at the origin, and moved to [rect].
  Path _path(Rect rect, TextDirection? textDirection, double extra) {
    if (_roundOnly) {
      return Path()..addRRect(_rrect(rect, textDirection, extra));
    }
    final cache = _paths[this] ??= {};
    final key = (rect.size, textDirection, extra);
    var path = cache[key];
    if (path == null) {
      if (cache.length >= 8) cache.clear();
      final (box, radii, styled) = _resolve(
        Offset.zero & rect.size,
        textDirection,
        extra,
      );
      path = cache[key] = _build(box, radii, styled);
    }
    return path.shift(rect.topLeft);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, textDirection, 0);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, textDirection, side.strokeInset);

  @override
  bool get preferPaintInterior => true;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) {
    if (_roundOnly) {
      canvas.drawRRect(_rrect(rect, textDirection, 0), paint);
    } else {
      canvas.drawPath(_path(rect, textDirection, 0), paint);
    }
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    if (side.width == 0) {
      // A hairline on the edge.
      if (_roundOnly) {
        canvas.drawRRect(_rrect(rect, textDirection, 0), side.toPaint());
      } else {
        canvas.drawPath(_path(rect, textDirection, 0), side.toPaint());
      }
      return;
    }
    if (_roundOnly) {
      canvas.drawDRRect(
        _rrect(rect, textDirection, -side.strokeOutset),
        _rrect(rect, textDirection, side.strokeInset),
        Paint()..color = side.color,
      );
      return;
    }
    // The stroke on its centre line, concentric with the outline.
    canvas.drawPath(
      _path(rect, textDirection, -side.strokeOffset / 2),
      side.toPaint(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RawCornerBorder &&
        other.side == side &&
        other.style == style &&
        other.styles == styles &&
        other.borderRadius == borderRadius &&
        other._fullness == _fullness &&
        other.maxRadius == maxRadius &&
        listEquals(other._mix, _mix) &&
        _sameCornerMix(other._cornerMix, _cornerMix) &&
        other._inset == _inset &&
        other._floor == _floor;
  }

  @override
  int get hashCode => Object.hash(
    side,
    style,
    styles,
    borderRadius,
    _fullness,
    maxRadius,
    _mix == null ? null : Object.hashAll(_mix),
    _cornerMix == null ? null : Object.hashAll(_cornerMix.expand((w) => w)),
    _inset,
    _floor,
  );

  static bool _sameCornerMix(List<List<double>>? a, List<List<double>>? b) {
    if (a == null || b == null) return a == b;
    for (var c = 0; c < 4; c++) {
      if (!listEquals(a[c], b[c])) return false;
    }
    return true;
  }

  @override
  String toString() {
    final (ts, te, bs, be) = _fullness;
    final fullAt = [
      if (ts >= 1) 'topStart',
      if (te >= 1) 'topEnd',
      if (bs >= 1) 'bottomStart',
      if (be >= 1) 'bottomEnd',
    ];
    final corners = full
        ? 'full'
        : fullAt.isEmpty
        ? '$borderRadius'
        : '$borderRadius, full at ${fullAt.join(', ')}';
    final own = styles == null || styles!.isEmpty
        ? ''
        : ' ${styles!.toStringShort()},';
    return '${objectRuntimeType(this, 'RawCornerBorder')}(${style.name},$own '
        '$corners, $side)';
  }
}

/// A [border] drawn with a dashed line. It can animate from and to a plain
/// border.
///
/// ```dart
/// const DecoratedBox(
///   decoration: ShapeDecoration(
///     shape: RawDashedBorder(
///       border: RoundedRectangleBorder(
///         side: BorderSide(color: Color(0xFF5B6270)),
///         borderRadius: BorderRadius.all(Radius.circular(8)),
///       ),
///       dashes: [6, 3],
///     ),
///   ),
///   child: SizedBox(width: 120, height: 48),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawDashedBorder extends OutlinedBorder {
  /// A [border] drawn with [dashes].
  const RawDashedBorder({
    required this.border,
    this.dashes = const [4, 4],
    this.phase = 0,
  });

  /// The border, whose side gives the colour and the width of the dashes.
  final OutlinedBorder border;

  /// The lengths of the dashes and gaps in turn: `[6, 3]` is a dash of 6 and a
  /// gap of 3.
  final List<double> dashes;

  /// How far into [dashes] the line starts.
  final double phase;

  /// The side of [border].
  @override
  BorderSide get side => border.side;

  @override
  EdgeInsetsGeometry get dimensions => border.dimensions;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      border.getOuterPath(rect, textDirection: textDirection);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      border.getInnerPath(rect, textDirection: textDirection);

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
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final side = this.side;
    if (side.style == BorderStyle.none) return;
    assert(
      dashes.isNotEmpty &&
          dashes.every((d) => d >= 0) &&
          dashes.any((d) => d > 0),
      'RawDashedBorder.dashes needs a length above 0 and none below.',
    );
    // The stroke's centre line: concentric with the outline where the
    // border is one of the corner borders, else the outline moved out or in.
    final corner = border is RoundedSuperellipseBorder
        ? null
        : RawCornerBorder.maybeFrom(border);
    final line = side.width == 0
        ? border.getOuterPath(rect, textDirection: textDirection)
        : corner != null
        ? corner._path(rect, textDirection, -side.strokeOffset / 2)
        : border.getOuterPath(
            rect.inflate(side.strokeOffset / 2),
            textDirection: textDirection,
          );
    canvas.drawPath(_dashed(line, dashes, phase), side.toPaint());
  }

  @override
  RawDashedBorder copyWith({
    BorderSide? side,
    OutlinedBorder? border,
    List<double>? dashes,
    double? phase,
  }) => RawDashedBorder(
    border: (border ?? this.border).copyWith(side: side),
    dashes: dashes ?? this.dashes,
    phase: phase ?? this.phase,
  );

  @override
  ShapeBorder scale(double t) {
    final scaled = border.scale(t);
    if (scaled is! OutlinedBorder) return scaled;
    return RawDashedBorder(
      border: scaled,
      dashes: [for (final d in dashes) d * t],
      phase: phase * t,
    );
  }

  static RawDashedBorder _lerp(RawDashedBorder a, RawDashedBorder b, double t) {
    final from = _even(a.dashes), to = _even(b.dashes);
    return RawDashedBorder(
      border: OutlinedBorder.lerp(a.border, b.border, t)!,
      dashes: from.length == to.length
          ? [
              for (var i = 0; i < from.length; i++)
                from[i] + (to[i] - from[i]) * t,
            ]
          : (t < .5 ? a.dashes : b.dashes),
      phase: a.phase + (b.phase - a.phase) * t,
    );
  }

  // [border] as these dashes with no gaps.
  RawDashedBorder _solid(OutlinedBorder border) => RawDashedBorder(
    border: border,
    dashes: [for (final (i, d) in _even(dashes).indexed) i.isEven ? d : 0],
    phase: phase,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => switch (a) {
    final RawDashedBorder a => _lerp(a, this, t),
    final OutlinedBorder a => _lerp(_solid(a), this, t),
    _ => super.lerpFrom(a, t),
  };

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => switch (b) {
    final RawDashedBorder b => _lerp(this, b, t),
    final OutlinedBorder b => _lerp(this, _solid(b), t),
    _ => super.lerpTo(b, t),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawDashedBorder &&
          other.border == border &&
          listEquals(other.dashes, dashes) &&
          other.phase == phase;

  @override
  int get hashCode => Object.hash(border, Object.hashAll(dashes), phase);

  @override
  String toString() =>
      '${objectRuntimeType(this, 'RawDashedBorder')}($border, $dashes'
      '${phase == 0 ? '' : ', phase: $phase'})';
}

// [dashes] with an even count: an odd one repeats, as SVG's dash arrays do.
List<double> _even(List<double> dashes) =>
    dashes.length.isOdd ? [...dashes, ...dashes] : dashes;

// [source] cut into [dashes], [phase] into the pattern at each contour's
// start.
Path _dashed(Path source, List<double> dashes, double phase) {
  final pattern = _even(dashes);
  final total = pattern.fold(0.0, (a, b) => a + b);
  if (pattern.isEmpty || total <= 0) return source;
  final out = Path();
  for (final metric in source.computeMetrics()) {
    var into = phase % total;
    var i = 0;
    while (into >= pattern[i]) {
      into -= pattern[i];
      i = (i + 1) % pattern.length;
    }
    var left = pattern[i] - into;
    var at = 0.0;
    while (at < metric.length) {
      final run = math.min(left, metric.length - at);
      if (i.isEven && run > 0) {
        out.addPath(metric.extractPath(at, at + run), Offset.zero);
      }
      at += run;
      i = (i + 1) % pattern.length;
      left = pattern[i];
    }
  }
  return out;
}

/// A corner size of a design system; [RawCornerScale] gives its radius.
///
/// {@category Shapes & painting}
enum RawCorner {
  /// Square, with a radius of 0.
  none,

  /// By default 4.
  extraSmall,

  /// By default 8.
  small,

  /// By default 12.
  medium,

  /// By default 16.
  large,

  /// By default 28.
  extraLarge,

  /// Completely round: a circle if the sides are equal.
  full,
}

/// A size for each corner, such as in the style of a component. A corner that
/// is null keeps the component's own size.
///
/// Start and end follow the reading direction. [RawCornerScale.borderOf] makes
/// a border from it.
///
/// ```dart
/// const RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none)
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawCorners with Diagnosticable {
  /// Sizes for some corners; a corner that is null keeps the component's own.
  const RawCorners({
    this.topStart,
    this.topEnd,
    this.bottomStart,
    this.bottomEnd,
  });

  /// The same size for every corner.
  const RawCorners.all(RawCorner step)
    : topStart = step,
      topEnd = step,
      bottomStart = step,
      bottomEnd = step;

  /// Sizes for some corners; the others are square.
  ///
  /// ```dart
  /// const RawCorners.only(topStart: RawCorner.large)
  /// ```
  const RawCorners.only({
    RawCorner this.topStart = RawCorner.none,
    RawCorner this.topEnd = RawCorner.none,
    RawCorner this.bottomStart = RawCorner.none,
    RawCorner this.bottomEnd = RawCorner.none,
  });

  /// One size for the two [top] corners and one for the two [bottom] corners. A
  /// side that is null keeps the component's own.
  ///
  /// ```dart
  /// const RawCorners.vertical(
  ///   top: RawCorner.extraLarge,
  ///   bottom: RawCorner.none,
  /// )
  /// ```
  const RawCorners.vertical({RawCorner? top, RawCorner? bottom})
    : topStart = top,
      topEnd = top,
      bottomStart = bottom,
      bottomEnd = bottom;

  /// One size for the two corners at the [start] and one for the two at the
  /// [end]. A side that is null keeps the component's own.
  ///
  /// ```dart
  /// const RawCorners.horizontal(start: RawCorner.full, end: RawCorner.none)
  /// ```
  const RawCorners.horizontal({RawCorner? start, RawCorner? end})
    : topStart = start,
      bottomStart = start,
      topEnd = end,
      bottomEnd = end;

  /// The top corner at the start, on the left in left-to-right languages.
  final RawCorner? topStart;

  /// The top corner at the end.
  final RawCorner? topEnd;

  /// The bottom corner at the start.
  final RawCorner? bottomStart;

  /// The bottom corner at the end.
  final RawCorner? bottomEnd;

  List<RawCorner?> get _all => [topStart, topEnd, bottomStart, bottomEnd];

  /// Whether all corners are null.
  bool get isEmpty =>
      topStart == null &&
      topEnd == null &&
      bottomStart == null &&
      bottomEnd == null;

  /// Whether all corners that aren't null have the same size.
  bool get isUniform => _all.nonNulls.toSet().length <= 1;

  /// A copy whose null corners come from [base].
  RawCorners over(RawCorners base) => RawCorners(
    topStart: topStart ?? base.topStart,
    topEnd: topEnd ?? base.topEnd,
    bottomStart: bottomStart ?? base.bottomStart,
    bottomEnd: bottomEnd ?? base.bottomEnd,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawCorners &&
          other.topStart == topStart &&
          other.topEnd == topEnd &&
          other.bottomStart == bottomStart &&
          other.bottomEnd == bottomEnd;

  @override
  int get hashCode => Object.hash(topStart, topEnd, bottomStart, bottomEnd);

  @override
  String toStringShort() {
    final given = [
      for (final (name, step) in [
        ('topStart', topStart),
        ('topEnd', topEnd),
        ('bottomStart', bottomStart),
        ('bottomEnd', bottomEnd),
      ])
        if (step != null) '$name: ${step.name}',
    ];
    return '${objectRuntimeType(this, 'RawCorners')}(${given.join(', ')})';
  }

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) =>
      toStringShort();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawCorner>('topStart', topStart, defaultValue: null))
      ..add(EnumProperty<RawCorner>('topEnd', topEnd, defaultValue: null))
      ..add(
        EnumProperty<RawCorner>('bottomStart', bottomStart, defaultValue: null),
      )
      ..add(
        EnumProperty<RawCorner>('bottomEnd', bottomEnd, defaultValue: null),
      );
  }
}

/// The corner sizes of a design system: a radius for each [RawCorner], and one
/// [style] for all. The defaults are those of Material 3.
///
/// ```dart
/// const RawCornerScale(small: 6, medium: 10, large: 20).border(
///   RawCorner.medium,
///   side: const BorderSide(color: Color(0xFF8A8F99)),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawCornerScale with Diagnosticable {
  /// Corner sizes in [style].
  const RawCornerScale({
    this.style = RawCornerStyle.round,
    this.extraSmall = 4,
    this.small = 8,
    this.medium = 12,
    this.large = 16,
    this.extraLarge = 28,
    this.fullMaxRadius,
  }) : _mix = null,
       assert(extraSmall >= 0 && extraSmall < double.infinity),
       assert(small >= 0 && small < double.infinity),
       assert(medium >= 0 && medium < double.infinity),
       assert(large >= 0 && large < double.infinity),
       assert(extraLarge >= 0 && extraLarge < double.infinity),
       assert(fullMaxRadius == null || fullMaxRadius >= 0);

  const RawCornerScale._raw({
    required this.style,
    required this.extraSmall,
    required this.small,
    required this.medium,
    required this.large,
    required this.extraLarge,
    required this.fullMaxRadius,
    required this._mix,
  });

  /// The style of the corners.
  final RawCornerStyle style;

  /// The radius of [RawCorner.extraSmall].
  final double extraSmall;

  /// The radius of [RawCorner.small].
  final double small;

  /// The radius of [RawCorner.medium].
  final double medium;

  /// The radius of [RawCorner.large].
  final double large;

  /// The radius of [RawCorner.extraLarge].
  final double extraLarge;

  /// The largest radius of [RawCorner.full]; null for no limit.
  final double? fullMaxRadius;

  final List<double>? _mix;

  /// The radius of [step]; infinity for [RawCorner.full].
  double radius(RawCorner step) => switch (step) {
    RawCorner.none => 0,
    RawCorner.extraSmall => extraSmall,
    RawCorner.small => small,
    RawCorner.medium => medium,
    RawCorner.large => large,
    RawCorner.extraLarge => extraLarge,
    RawCorner.full => double.infinity,
  };

  /// A border whose corners all have the size [step].
  RawCornerBorder border(RawCorner step, {BorderSide side = BorderSide.none}) {
    final full = step == RawCorner.full;
    return RawCornerBorder._raw(
      side: side,
      style: style,
      borderRadius: full || step == RawCorner.none
          ? BorderRadius.zero
          : BorderRadius.all(Radius.circular(radius(step))),
      fullness: full ? _allFull : _noneFull,
      maxRadius: full ? fullMaxRadius : null,
      mix: _mix,
      inset: null,
      floor: 0,
    );
  }

  /// A border with a size for each corner; a corner that is null is square.
  ///
  /// ```dart
  /// const RawCornerScale(style: RawCornerStyle.bevel).borderOf(
  ///   const RawCorners.all(RawCorner.medium).over(
  ///     const RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none),
  ///   ),
  /// )
  /// ```
  RawCornerBorder borderOf(
    RawCorners corners, {
    BorderSide side = BorderSide.none,
  }) {
    final ts = corners.topStart ?? RawCorner.none;
    final te = corners.topEnd ?? RawCorner.none;
    final bs = corners.bottomStart ?? RawCorner.none;
    final be = corners.bottomEnd ?? RawCorner.none;
    if (ts == te && te == bs && bs == be) return border(ts, side: side);
    Radius at(RawCorner step) =>
        step == RawCorner.none || step == RawCorner.full
        ? Radius.zero
        : Radius.circular(radius(step));
    double fullAt(RawCorner step) => step == RawCorner.full ? 1 : 0;
    final anyFull = [ts, te, bs, be].contains(RawCorner.full);
    return RawCornerBorder._raw(
      side: side,
      style: style,
      borderRadius: BorderRadiusDirectional.only(
        topStart: at(ts),
        topEnd: at(te),
        bottomStart: at(bs),
        bottomEnd: at(be),
      ),
      fullness: (fullAt(ts), fullAt(te), fullAt(bs), fullAt(be)),
      maxRadius: anyFull ? fullMaxRadius : null,
      mix: _mix,
      inset: null,
      floor: 0,
    );
  }

  /// A copy with every radius multiplied by [factor], for a rounder or squarer
  /// design.
  RawCornerScale scaled(double factor) {
    assert(factor >= 0 && factor < double.infinity);
    return RawCornerScale._raw(
      style: style,
      extraSmall: extraSmall * factor,
      small: small * factor,
      medium: medium * factor,
      large: large * factor,
      extraLarge: extraLarge * factor,
      fullMaxRadius: fullMaxRadius == null ? null : fullMaxRadius! * factor,
      mix: _mix,
    );
  }

  /// A copy with the given fields replaced.
  RawCornerScale copyWith({
    RawCornerStyle? style,
    double? extraSmall,
    double? small,
    double? medium,
    double? large,
    double? extraLarge,
    double? fullMaxRadius,
  }) => RawCornerScale._raw(
    style: style ?? this.style,
    extraSmall: extraSmall ?? this.extraSmall,
    small: small ?? this.small,
    medium: medium ?? this.medium,
    large: large ?? this.large,
    extraLarge: extraLarge ?? this.extraLarge,
    fullMaxRadius: fullMaxRadius ?? this.fullMaxRadius,
    mix: style == null ? _mix : null,
  );

  /// Blends [a] and [b], from one corner style to the other too.
  static RawCornerScale lerp(RawCornerScale a, RawCornerScale b, double t) {
    if (identical(a, b)) return a;
    final weights = _lerpWeights(
      a._mix ?? _oneHot(a.style),
      b._mix ?? _oneHot(b.style),
      t,
    );
    return RawCornerScale._raw(
      style: _dominant(weights),
      extraSmall: lerpDouble(a.extraSmall, b.extraSmall, t)!,
      small: lerpDouble(a.small, b.small, t)!,
      medium: lerpDouble(a.medium, b.medium, t)!,
      large: lerpDouble(a.large, b.large, t)!,
      extraLarge: lerpDouble(a.extraLarge, b.extraLarge, t)!,
      fullMaxRadius: a.fullMaxRadius != null && b.fullMaxRadius != null
          ? lerpDouble(a.fullMaxRadius, b.fullMaxRadius, t)
          : (t < 0.5 ? a.fullMaxRadius : b.fullMaxRadius),
      mix: _mixOrNull(weights),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawCornerScale &&
          other.style == style &&
          other.extraSmall == extraSmall &&
          other.small == small &&
          other.medium == medium &&
          other.large == large &&
          other.extraLarge == extraLarge &&
          other.fullMaxRadius == fullMaxRadius &&
          listEquals(other._mix, _mix);

  @override
  int get hashCode => Object.hash(
    style,
    extraSmall,
    small,
    medium,
    large,
    extraLarge,
    fullMaxRadius,
    _mix == null ? null : Object.hashAll(_mix),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawCornerStyle>('style', style))
      ..add(DoubleProperty('extraSmall', extraSmall))
      ..add(DoubleProperty('small', small))
      ..add(DoubleProperty('medium', medium))
      ..add(DoubleProperty('large', large))
      ..add(DoubleProperty('extraLarge', extraLarge))
      ..add(DoubleProperty('fullMaxRadius', fullMaxRadius, defaultValue: null));
  }
}

/// The shapes of a design system's theme: its [corners], the width of its lines
/// and the strength of its shadows.
///
/// ```dart
/// RawShapeScheme.lerp(
///   const RawShapeScheme(stroke: 2),
///   const RawShapeScheme(
///     corners: RawCornerScale(style: RawCornerStyle.bevel),
///     stroke: 3,
///   ),
///   0.5,
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawShapeScheme with Diagnosticable {
  /// A scheme of [corners], [stroke] and [depth].
  const RawShapeScheme({
    this.corners = const RawCornerScale(),
    this.stroke,
    this.depth,
  }) : assert(stroke == null || (stroke >= 0 && stroke < double.infinity)),
       assert(depth == null || (depth >= 0 && depth < double.infinity));

  const RawShapeScheme._raw(this.corners, this.stroke, this.depth);

  /// The corner sizes.
  final RawCornerScale corners;

  /// The width of lines and borders; null if the design system has no setting
  /// for it.
  final double? stroke;

  /// The strength of shadows and raised edges, where 1 is the design system's
  /// own; null if it has no setting for it.
  final double? depth;

  /// A copy with the given fields replaced.
  RawShapeScheme copyWith({
    RawCornerScale? corners,
    double? stroke,
    double? depth,
  }) => RawShapeScheme(
    corners: corners ?? this.corners,
    stroke: stroke ?? this.stroke,
    depth: depth ?? this.depth,
  );

  /// Blends [a] and [b]. A value that is null on one side changes half way.
  static RawShapeScheme lerp(RawShapeScheme a, RawShapeScheme b, double t) {
    if (identical(a, b)) return a;
    double? open(double? x, double? y) =>
        x != null && y != null ? lerpDouble(x, y, t) : (t < 0.5 ? x : y);
    return RawShapeScheme._raw(
      RawCornerScale.lerp(a.corners, b.corners, t),
      open(a.stroke, b.stroke),
      open(a.depth, b.depth),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawShapeScheme &&
          other.corners == corners &&
          other.stroke == stroke &&
          other.depth == depth;

  @override
  int get hashCode => Object.hash(corners, stroke, depth);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawCornerScale>('corners', corners))
      ..add(DoubleProperty('stroke', stroke, defaultValue: null))
      ..add(DoubleProperty('depth', depth, defaultValue: null));
  }
}

/// A range for one of a design system's shape values, such as for a slider in
/// an editor. It limits nothing by itself.
///
/// ```dart
/// const RawBand(10, 20).clamp(40)
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawBand {
  /// A range from [min] to [max].
  const RawBand(this.min, this.max) : assert(min >= 0), assert(min <= max);

  /// A single value that can't change.
  const RawBand.fixed(double value) : this(value, value);

  /// Any value from 0.
  static const RawBand any = RawBand(0, double.infinity);

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// Whether [min] and [max] are the same.
  bool get isFixed => min == max;

  /// Whether [value] is in the range.
  bool contains(double value) => value >= min && value <= max;

  /// The value in the range that is nearest to [value].
  double clamp(double value) => value.clamp(min, max).toDouble();

  @override
  bool operator ==(Object other) =>
      other is RawBand && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => isFixed
      ? 'RawBand.fixed(${_number(min)})'
      : 'RawBand(${_number(min)}, ${_number(max)})';
}

String _number(double v) =>
    v.isFinite && v == v.roundToDouble() ? '${v.round()}' : '$v';

// Corner styles that stand in for each other, nearest first.
const List<List<RawCornerStyle>> _kin = [
  [RawCornerStyle.round, RawCornerStyle.continuous],
  [RawCornerStyle.bevel, RawCornerStyle.notch, RawCornerStyle.step],
  [RawCornerStyle.concave],
];

/// The corner styles and ranges that fit a design system, for sliders in an
/// editor and for tests of its presets.
///
/// They limit nothing by themselves: a design system draws any [RawShapeScheme]
/// as given.
///
/// ```dart
/// const RawShapeRanges(
///   medium: RawBand(10, 20),
///   stroke: RawBand(1, 3),
/// ).describe(
///   const RawShapeScheme(corners: RawCornerScale(medium: 40), stroke: 2),
/// )
/// ```
///
/// {@category Shapes & painting}
@immutable
class RawShapeRanges with Diagnosticable {
  /// The ranges for a design system; one left out allows any value.
  const RawShapeRanges({
    this.styles = const {RawCornerStyle.round},
    this.extraSmall = RawBand.any,
    this.small = RawBand.any,
    this.medium = RawBand.any,
    this.large = RawBand.any,
    this.extraLarge = RawBand.any,
    this.fullMaxRadius,
    this.stroke,
    this.depth,
  });

  /// The corner styles that fit, the default first.
  final Set<RawCornerStyle> styles;

  /// The range of [RawCornerScale.extraSmall].
  final RawBand extraSmall;

  /// The range of [RawCornerScale.small].
  final RawBand small;

  /// The range of [RawCornerScale.medium].
  final RawBand medium;

  /// The range of [RawCornerScale.large].
  final RawBand large;

  /// The range of [RawCornerScale.extraLarge].
  final RawBand extraLarge;

  /// The range of [RawCornerScale.fullMaxRadius]; null allows any value.
  final RawBand? fullMaxRadius;

  /// The range of [RawShapeScheme.stroke]; null if the design system has no
  /// setting for it.
  final RawBand? stroke;

  /// The range of [RawShapeScheme.depth]; null if the design system has no
  /// setting for it.
  final RawBand? depth;

  /// Whether every value of [scheme] is in its range.
  bool contains(RawShapeScheme scheme) => _outside(scheme).isEmpty;

  /// What in [scheme] is out of range, one text for each value, such as "medium
  /// 40, past the range's most, 20". Don't test for the exact text, which can
  /// change.
  List<String> describe(RawShapeScheme scheme) => _outside(scheme);

  /// A copy of [scheme] with every value moved into its range, and with the
  /// nearest style that fits. Use it for a reset in an editor.
  RawShapeScheme fit(RawShapeScheme scheme) {
    final c = scheme.corners;
    return RawShapeScheme(
      corners: RawCornerScale(
        style: _nearestStyle(c.style),
        extraSmall: extraSmall.clamp(math.max(c.extraSmall, 0)),
        small: small.clamp(math.max(c.small, 0)),
        medium: medium.clamp(math.max(c.medium, 0)),
        large: large.clamp(math.max(c.large, 0)),
        extraLarge: extraLarge.clamp(math.max(c.extraLarge, 0)),
        fullMaxRadius: c.fullMaxRadius == null || fullMaxRadius == null
            ? c.fullMaxRadius
            : fullMaxRadius!.clamp(c.fullMaxRadius!),
      ),
      stroke: stroke == null || scheme.stroke == null
          ? scheme.stroke
          : stroke!.clamp(math.max(scheme.stroke!, 0)),
      depth: depth == null || scheme.depth == null
          ? scheme.depth
          : depth!.clamp(math.max(scheme.depth!, 0)),
    );
  }

  // The allowed style nearest [style]: itself when allowed, else the first
  // allowed of its kin, else the default.
  RawCornerStyle _nearestStyle(RawCornerStyle style) {
    assert(styles.isNotEmpty, 'a look uses at least one corner style');
    if (styles.contains(style)) return style;
    for (final kin in _kin) {
      if (!kin.contains(style)) continue;
      for (final s in kin) {
        if (styles.contains(s)) return s;
      }
    }
    return styles.first;
  }

  List<String> _outside(RawShapeScheme scheme) {
    final c = scheme.corners;
    final out = <String>[];
    void band(String name, double value, RawBand range) {
      if (range.contains(value)) return;
      final end = value > range.max ? 'most' : 'least';
      out.add(
        '$name ${_number(value)}, past the range\'s $end, '
        '${_number(value > range.max ? range.max : range.min)}',
      );
    }

    if (!styles.contains(c.style)) {
      out.add(
        'style ${c.style.name}, not one of '
        '${styles.map((s) => s.name).join(', ')}',
      );
    }
    band('extraSmall', c.extraSmall, extraSmall);
    band('small', c.small, small);
    band('medium', c.medium, medium);
    band('large', c.large, large);
    band('extraLarge', c.extraLarge, extraLarge);
    if (c.fullMaxRadius != null && fullMaxRadius != null) {
      band('fullMaxRadius', c.fullMaxRadius!, fullMaxRadius!);
    }
    for (final (name, value, range) in [
      ('stroke', scheme.stroke, stroke),
      ('depth', scheme.depth, depth),
    ]) {
      if (value == null) continue;
      if (range == null) {
        out.add('$name ${_number(value)}, a look with no $name range');
      } else {
        band(name, value, range);
      }
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawShapeRanges &&
          setEquals(other.styles, styles) &&
          other.extraSmall == extraSmall &&
          other.small == small &&
          other.medium == medium &&
          other.large == large &&
          other.extraLarge == extraLarge &&
          other.fullMaxRadius == fullMaxRadius &&
          other.stroke == stroke &&
          other.depth == depth;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(styles),
    extraSmall,
    small,
    medium,
    large,
    extraLarge,
    fullMaxRadius,
    stroke,
    depth,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawCornerStyle>('styles', styles))
      ..add(DiagnosticsProperty<RawBand>('extraSmall', extraSmall))
      ..add(DiagnosticsProperty<RawBand>('small', small))
      ..add(DiagnosticsProperty<RawBand>('medium', medium))
      ..add(DiagnosticsProperty<RawBand>('large', large))
      ..add(DiagnosticsProperty<RawBand>('extraLarge', extraLarge))
      ..add(
        DiagnosticsProperty<RawBand>(
          'fullMaxRadius',
          fullMaxRadius,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<RawBand>('stroke', stroke, defaultValue: null))
      ..add(DiagnosticsProperty<RawBand>('depth', depth, defaultValue: null));
  }
}

/// How far [shadows] reach outside a box on each side, such as to leave space
/// for them in a scroll view. A [BlurStyle.inner] shadow doesn't count.
///
/// ```dart
/// rawShadowExtent(const [
///   BoxShadow(color: Color(0x33000000), offset: Offset(0, 4), blurRadius: 8),
/// ])
/// ```
///
/// {@category Shapes & painting}
EdgeInsets rawShadowExtent(List<BoxShadow> shadows) {
  var left = 0.0, top = 0.0, right = 0.0, bottom = 0.0;
  for (final s in shadows) {
    if (s.blurStyle == BlurStyle.inner) continue;
    final reach = s.spreadRadius + s.blurRadius * 2;
    left = math.max(left, reach - s.offset.dx);
    right = math.max(right, reach + s.offset.dx);
    top = math.max(top, reach - s.offset.dy);
    bottom = math.max(bottom, reach + s.offset.dy);
  }
  return EdgeInsets.fromLTRB(left, top, right, bottom);
}
