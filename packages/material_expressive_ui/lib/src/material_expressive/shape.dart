/// Corners, Material's special shapes, and changes from one shape to another.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/shape/graphics/graphics.dart';
import 'parts/shape/library.dart';
import 'internal/shape/library_shapes.g.dart';
import 'internal/tokens/keys.g.dart';

export 'internal/shape/library_shapes.g.dart' show ExpressiveMaterialShape;
export 'internal/tokens/keys.g.dart' show ExpressiveShapeKey;

/// The steps for corners, the smallest first.
enum ExpressiveCorner {
  /// No rounding.
  none,

  /// 4.
  extraSmall,

  /// 8.
  small,

  /// 12.
  medium,

  /// 16.
  large,

  /// 20.
  largeIncreased,

  /// 28.
  extraLarge,

  /// 32.
  extraLargeIncreased,

  /// 48.
  extraExtraLarge,

  /// Round: half of the shorter side.
  full,
}

/// The size of a corner: a length, or a part of the shape's shorter side.
@immutable
class ExpressiveCornerSize {
  /// A corner of [dp] logical pixels.
  const ExpressiveCornerSize.dp(this.dp) : fraction = 0;

  /// A corner that is a part of the shorter side; 0.5 is fully round.
  const ExpressiveCornerSize.fraction(this.fraction) : dp = 0;

  const ExpressiveCornerSize._(this.dp, this.fraction);

  /// A square corner.
  static const ExpressiveCornerSize zero = ExpressiveCornerSize.dp(0);

  /// The length, in logical pixels.
  final double dp;

  /// The part of the shorter side.
  final double fraction;

  /// The radius on a shape of [size].
  double resolve(Size size) => dp + fraction * size.shortestSide;

  /// The corner with its length times [t].
  ExpressiveCornerSize scale(double t) =>
      ExpressiveCornerSize._(dp * t, fraction);

  /// The corner between [a] and [b].
  static ExpressiveCornerSize lerp(
    ExpressiveCornerSize a,
    ExpressiveCornerSize b,
    double t,
  ) => ExpressiveCornerSize._(
    lerpDouble(a.dp, b.dp, t)!,
    lerpDouble(a.fraction, b.fraction, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is ExpressiveCornerSize &&
      other.dp == dp &&
      other.fraction == fraction;

  @override
  int get hashCode => Object.hash(dp, fraction);

  @override
  String toString() => 'ExpressiveCornerSize(dp: $dp, fraction: $fraction)';
}

/// A rectangle with a size for each corner. Start and end follow the reading
/// direction.
@immutable
class ExpressiveCornerBorder extends OutlinedBorder {
  /// A rectangle with these corners.
  const ExpressiveCornerBorder({
    super.side,
    this.topStart = ExpressiveCornerSize.zero,
    this.topEnd = ExpressiveCornerSize.zero,
    this.bottomEnd = ExpressiveCornerSize.zero,
    this.bottomStart = ExpressiveCornerSize.zero,
    this.style = RawCornerStyle.round,
    this.keepsBody = false,
  });

  /// A rectangle with the same size for every corner.
  const ExpressiveCornerBorder.all(
    ExpressiveCornerSize corner, {
    super.side,
    this.style = RawCornerStyle.round,
    this.keepsBody = false,
  }) : topStart = corner,
       topEnd = corner,
       bottomEnd = corner,
       bottomStart = corner;

  /// The top corner at the start.
  final ExpressiveCornerSize topStart;

  /// The top corner at the end.
  final ExpressiveCornerSize topEnd;

  /// The bottom corner at the end.
  final ExpressiveCornerSize bottomEnd;

  /// The bottom corner at the start.
  final ExpressiveCornerSize bottomStart;

  /// How the corners are cut: round, or another style.
  final RawCornerStyle style;

  /// Whether corners that are cut inward take at most a third of the shorter
  /// side, so that they never meet.
  final bool keepsBody;

  /// The shape with only its top corners. [bottom] is for the others.
  ExpressiveCornerBorder top([
    ExpressiveCornerSize bottom = ExpressiveCornerSize.zero,
  ]) => _with(bottomStart: bottom, bottomEnd: bottom);

  /// The shape with only its bottom corners. [top] is for the others.
  ExpressiveCornerBorder bottom([
    ExpressiveCornerSize top = ExpressiveCornerSize.zero,
  ]) => _with(topStart: top, topEnd: top);

  /// The shape with only its corners at the start. [end] is for the others.
  ExpressiveCornerBorder start([
    ExpressiveCornerSize end = ExpressiveCornerSize.zero,
  ]) => _with(topEnd: end, bottomEnd: end);

  /// The shape with only its corners at the end. [start] is for the others.
  ExpressiveCornerBorder end([
    ExpressiveCornerSize start = ExpressiveCornerSize.zero,
  ]) => _with(topStart: start, bottomStart: start);

  ExpressiveCornerBorder _with({
    BorderSide? side,
    ExpressiveCornerSize? topStart,
    ExpressiveCornerSize? topEnd,
    ExpressiveCornerSize? bottomEnd,
    ExpressiveCornerSize? bottomStart,
  }) => ExpressiveCornerBorder(
    style: style,
    keepsBody: keepsBody,
    side: side ?? this.side,
    topStart: topStart ?? this.topStart,
    topEnd: topEnd ?? this.topEnd,
    bottomEnd: bottomEnd ?? this.bottomEnd,
    bottomStart: bottomStart ?? this.bottomStart,
  );

  /// The radius of each corner on [rect].
  BorderRadius radiiOn(Rect rect, [TextDirection? textDirection]) {
    // Half the shorter side; an inward cut (notch, step, concave) of a
    // theme's own step a third, so the part keeps a body between its cuts
    // ([keepsBody]).
    final limit =
        rect.shortestSide *
        switch (style) {
          RawCornerStyle.notch ||
          RawCornerStyle.step ||
          RawCornerStyle.concave when keepsBody => 1 / 3,
          _ => 0.5,
        };
    Radius r(ExpressiveCornerSize corner) =>
        Radius.circular(math.min(corner.resolve(rect.size), limit));
    return BorderRadiusDirectional.only(
      topStart: r(topStart),
      topEnd: r(topEnd),
      bottomEnd: r(bottomEnd),
      bottomStart: r(bottomStart),
    ).resolve(textDirection ?? TextDirection.ltr);
  }

  OutlinedBorder _on(Rect rect, TextDirection? textDirection) =>
      style == RawCornerStyle.round
      ? RoundedRectangleBorder(
          side: side,
          borderRadius: radiiOn(rect, textDirection),
        )
      : RawCornerBorder(
          side: side,
          style: style,
          borderRadius: radiiOn(rect, textDirection),
        );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  ExpressiveCornerBorder copyWith({BorderSide? side}) => _with(side: side);

  @override
  ExpressiveCornerBorder scale(double t) => ExpressiveCornerBorder(
    style: style,
    keepsBody: keepsBody,
    side: side.scale(t),
    topStart: topStart.scale(t),
    topEnd: topEnd.scale(t),
    bottomEnd: bottomEnd.scale(t),
    bottomStart: bottomStart.scale(t),
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ExpressiveCornerBorder) {
      return ExpressiveCornerBorder.lerp(a, this, t);
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ExpressiveCornerBorder) {
      return ExpressiveCornerBorder.lerp(this, b, t);
    }
    return super.lerpTo(b, t);
  }

  /// The shape between [a] and [b].
  static ExpressiveCornerBorder lerp(
    ExpressiveCornerBorder a,
    ExpressiveCornerBorder b,
    double t,
  ) => ExpressiveCornerBorder(
    // Corner styles do not interpolate: the nearer end's.
    style: t < .5 ? a.style : b.style,
    keepsBody: t < .5 ? a.keepsBody : b.keepsBody,
    side: BorderSide.lerp(a.side, b.side, t),
    topStart: ExpressiveCornerSize.lerp(a.topStart, b.topStart, t),
    topEnd: ExpressiveCornerSize.lerp(a.topEnd, b.topEnd, t),
    bottomEnd: ExpressiveCornerSize.lerp(a.bottomEnd, b.bottomEnd, t),
    bottomStart: ExpressiveCornerSize.lerp(a.bottomStart, b.bottomStart, t),
  );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _on(rect, textDirection).getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _on(rect, textDirection).getOuterPath(rect, textDirection: textDirection);

  @override
  bool get preferPaintInterior => true;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => _on(
    rect,
    textDirection,
  ).paintInterior(canvas, rect, paint, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) => _on(
    rect,
    textDirection,
  ).paint(canvas, rect, textDirection: textDirection);

  @override
  bool operator ==(Object other) =>
      other is ExpressiveCornerBorder &&
      other.side == side &&
      other.topStart == topStart &&
      other.topEnd == topEnd &&
      other.bottomEnd == bottomEnd &&
      other.bottomStart == bottomStart &&
      other.style == style &&
      other.keepsBody == keepsBody;

  @override
  int get hashCode => Object.hash(
    side,
    topStart,
    topEnd,
    bottomEnd,
    bottomStart,
    style,
    keepsBody,
  );

  @override
  String toString() =>
      'ExpressiveCornerBorder($topStart, $topEnd, $bottomEnd, $bottomStart'
      '${style == RawCornerStyle.round ? '' : ', ${style.name}'}'
      '${keepsBody ? ', keeps body' : ''})';
}

/// The corners of a component that a style's `corners` change.
///
/// Where components are joined, only the outer corners change.
@immutable
class ExpressiveOuterCorners {
  /// The corners that change; all unless you say otherwise.
  const ExpressiveOuterCorners({
    this.topStart = true,
    this.topEnd = true,
    this.bottomStart = true,
    this.bottomEnd = true,
  });

  /// Every corner.
  static const ExpressiveOuterCorners all = ExpressiveOuterCorners();

  /// The corners at the start, for the first in a row.
  static const ExpressiveOuterCorners start = ExpressiveOuterCorners(
    topEnd: false,
    bottomEnd: false,
  );

  /// The corners at the end, for the last in a row.
  static const ExpressiveOuterCorners end = ExpressiveOuterCorners(
    topStart: false,
    bottomStart: false,
  );

  /// The corners at the top, for the first in a column.
  static const ExpressiveOuterCorners top = ExpressiveOuterCorners(
    bottomStart: false,
    bottomEnd: false,
  );

  /// The corners at the bottom, for the last in a column.
  static const ExpressiveOuterCorners bottom = ExpressiveOuterCorners(
    topStart: false,
    topEnd: false,
  );

  /// The outer corners of item [index] of [count] in a row.
  static ExpressiveOuterCorners inRow(int index, int count) => count <= 1
      ? all
      : index == 0
      ? start
      : index == count - 1
      ? end
      : none;

  /// The outer corners of item [index] of [count] in a column.
  static ExpressiveOuterCorners inColumn(int index, int count) => count <= 1
      ? all
      : index == 0
      ? top
      : index == count - 1
      ? bottom
      : none;

  /// No corner.
  static const ExpressiveOuterCorners none = ExpressiveOuterCorners(
    topStart: false,
    topEnd: false,
    bottomStart: false,
    bottomEnd: false,
  );

  /// Whether the top corner at the start changes.
  final bool topStart;

  /// Whether the top corner at the end changes.
  final bool topEnd;

  /// Whether the bottom corner at the start changes.
  final bool bottomStart;

  /// Whether the bottom corner at the end changes.
  final bool bottomEnd;

  /// [corners], with null for those that don't change.
  RawCorners? of(RawCorners? corners) => corners == null
      ? null
      : RawCorners(
          topStart: topStart ? corners.topStart : null,
          topEnd: topEnd ? corners.topEnd : null,
          bottomStart: bottomStart ? corners.bottomStart : null,
          bottomEnd: bottomEnd ? corners.bottomEnd : null,
        );

  @override
  bool operator ==(Object other) =>
      other is ExpressiveOuterCorners &&
      other.topStart == topStart &&
      other.topEnd == topEnd &&
      other.bottomStart == bottomStart &&
      other.bottomEnd == bottomEnd;

  @override
  int get hashCode => Object.hash(topStart, topEnd, bottomStart, bottomEnd);
}

/// The shapes of a theme, one for each step of its corners.
@immutable
class ExpressiveShapes with Diagnosticable {
  /// A shape for each step.
  const ExpressiveShapes({
    required this.none,
    required this.extraSmall,
    required this.small,
    required this.medium,
    required this.large,
    required this.largeIncreased,
    required this.extraLarge,
    required this.extraLargeIncreased,
    required this.extraExtraLarge,
    required this.full,
  });

  /// The shapes from the five steps of [scheme]; the steps between them follow
  /// from these.
  factory ExpressiveShapes.fromScheme(RawShapeScheme scheme) {
    final c = scheme.corners;
    ExpressiveCornerBorder at(double dp) => ExpressiveCornerBorder.all(
      ExpressiveCornerSize.dp(dp),
      style: c.style,
      keepsBody: true,
    );
    // A pill or a circle (an indicator, a switch's thumb, an avatar, a chip
    // set to full) keeps its round form in every corner style: a bevel turns
    // a pill into a long hexagon, an inward cut at half the side splits it.
    // The style goes to the containers, the steps below full.
    final fullMax = c.fullMaxRadius;
    return ExpressiveShapes(
      none: const ExpressiveCornerBorder(),
      extraSmall: at(c.extraSmall),
      small: at(c.small),
      medium: at(c.medium),
      large: at(c.large),
      largeIncreased: at(c.large + 4),
      extraLarge: at(c.extraLarge),
      extraLargeIncreased: at(c.extraLarge + 4),
      extraExtraLarge: at(c.extraLarge * 12 / 7),
      // Half the shorter side; at most [RawCornerScale.fullMaxRadius] when
      // the scheme caps it (a dp corner stops at half the side anyway).
      full: ExpressiveCornerBorder.all(
        fullMax == null
            ? const ExpressiveCornerSize.fraction(.5)
            : ExpressiveCornerSize.dp(fullMax),
        keepsBody: true,
      ),
    );
  }

  /// Square corners.
  final ExpressiveCornerBorder none;

  /// The extra small step.
  final ExpressiveCornerBorder extraSmall;

  /// The small step.
  final ExpressiveCornerBorder small;

  /// The medium step.
  final ExpressiveCornerBorder medium;

  /// The large step.
  final ExpressiveCornerBorder large;

  /// The step after large.
  final ExpressiveCornerBorder largeIncreased;

  /// The extra large step.
  final ExpressiveCornerBorder extraLarge;

  /// The step after extra large.
  final ExpressiveCornerBorder extraLargeIncreased;

  /// The largest step before round.
  final ExpressiveCornerBorder extraExtraLarge;

  /// Round ends.
  final ExpressiveCornerBorder full;

  /// A copy with some of the steps replaced.
  ExpressiveShapes copyWith({
    ExpressiveCornerBorder? none,
    ExpressiveCornerBorder? extraSmall,
    ExpressiveCornerBorder? small,
    ExpressiveCornerBorder? medium,
    ExpressiveCornerBorder? large,
    ExpressiveCornerBorder? largeIncreased,
    ExpressiveCornerBorder? extraLarge,
    ExpressiveCornerBorder? extraLargeIncreased,
    ExpressiveCornerBorder? extraExtraLarge,
    ExpressiveCornerBorder? full,
  }) => ExpressiveShapes(
    none: none ?? this.none,
    extraSmall: extraSmall ?? this.extraSmall,
    small: small ?? this.small,
    medium: medium ?? this.medium,
    large: large ?? this.large,
    largeIncreased: largeIncreased ?? this.largeIncreased,
    extraLarge: extraLarge ?? this.extraLarge,
    extraLargeIncreased: extraLargeIncreased ?? this.extraLargeIncreased,
    extraExtraLarge: extraExtraLarge ?? this.extraExtraLarge,
    full: full ?? this.full,
  );

  /// The shapes between [a] and [b].
  static ExpressiveShapes lerp(
    ExpressiveShapes a,
    ExpressiveShapes b,
    double t,
  ) => ExpressiveShapes(
    none: ExpressiveCornerBorder.lerp(a.none, b.none, t),
    extraSmall: ExpressiveCornerBorder.lerp(a.extraSmall, b.extraSmall, t),
    small: ExpressiveCornerBorder.lerp(a.small, b.small, t),
    medium: ExpressiveCornerBorder.lerp(a.medium, b.medium, t),
    large: ExpressiveCornerBorder.lerp(a.large, b.large, t),
    largeIncreased: ExpressiveCornerBorder.lerp(
      a.largeIncreased,
      b.largeIncreased,
      t,
    ),
    extraLarge: ExpressiveCornerBorder.lerp(a.extraLarge, b.extraLarge, t),
    extraLargeIncreased: ExpressiveCornerBorder.lerp(
      a.extraLargeIncreased,
      b.extraLargeIncreased,
      t,
    ),
    extraExtraLarge: ExpressiveCornerBorder.lerp(
      a.extraExtraLarge,
      b.extraExtraLarge,
      t,
    ),
    full: ExpressiveCornerBorder.lerp(a.full, b.full, t),
  );

  /// The shape for [corner].
  ExpressiveCornerBorder corner(ExpressiveCorner corner) => switch (corner) {
    ExpressiveCorner.none => none,
    ExpressiveCorner.extraSmall => extraSmall,
    ExpressiveCorner.small => small,
    ExpressiveCorner.medium => medium,
    ExpressiveCorner.large => large,
    ExpressiveCorner.largeIncreased => largeIncreased,
    ExpressiveCorner.extraLarge => extraLarge,
    ExpressiveCorner.extraLargeIncreased => extraLargeIncreased,
    ExpressiveCorner.extraExtraLarge => extraExtraLarge,
    ExpressiveCorner.full => full,
  };

  /// The shape for one of Material's names, such as only the top corners of a
  /// step.
  ExpressiveCornerBorder of(ExpressiveShapeKey key) => switch (key) {
    ExpressiveShapeKey.cornerNone => none,
    ExpressiveShapeKey.cornerExtraSmall => extraSmall,
    ExpressiveShapeKey.cornerExtraSmallTop => extraSmall.top(),
    ExpressiveShapeKey.cornerSmall => small,
    ExpressiveShapeKey.cornerMedium => medium,
    ExpressiveShapeKey.cornerLarge => large,
    ExpressiveShapeKey.cornerLargeTop => large.top(),
    ExpressiveShapeKey.cornerLargeStart => large.start(),
    ExpressiveShapeKey.cornerLargeEnd => large.end(),
    ExpressiveShapeKey.cornerLargeIncreased => largeIncreased,
    ExpressiveShapeKey.cornerExtraLarge => extraLarge,
    ExpressiveShapeKey.cornerExtraLargeTop => extraLarge.top(),
    ExpressiveShapeKey.cornerExtraLargeIncreased => extraLargeIncreased,
    ExpressiveShapeKey.cornerExtraExtraLarge => extraExtraLarge,
    ExpressiveShapeKey.cornerFull => full,
  };

  @override
  bool operator ==(Object other) =>
      other is ExpressiveShapes &&
      other.none == none &&
      other.extraSmall == extraSmall &&
      other.small == small &&
      other.medium == medium &&
      other.large == large &&
      other.largeIncreased == largeIncreased &&
      other.extraLarge == extraLarge &&
      other.extraLargeIncreased == extraLargeIncreased &&
      other.extraExtraLarge == extraExtraLarge &&
      other.full == full;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, corner) in <(String, ExpressiveCornerBorder)>[
      ('none', none),
      ('extraSmall', extraSmall),
      ('small', small),
      ('medium', medium),
      ('large', large),
      ('largeIncreased', largeIncreased),
      ('extraLarge', extraLarge),
      ('extraLargeIncreased', extraLargeIncreased),
      ('extraExtraLarge', extraExtraLarge),
      ('full', full),
    ]) {
      properties.add(DiagnosticsProperty<ExpressiveCornerBorder>(name, corner));
    }
  }

  @override
  int get hashCode => Object.hash(
    none,
    extraSmall,
    small,
    medium,
    large,
    largeIncreased,
    extraLarge,
    extraLargeIncreased,
    extraExtraLarge,
    full,
  );
}

/// The outline of [shape] in [rect].
Path expressiveLibraryShapePath(ExpressiveMaterialShape shape, Rect rect) {
  final stretched = expressiveLibraryUnitPath(shape)
      .transform(Matrix4.diagonal3Values(rect.width, rect.height, 1).storage);
  return stretched.shift(rect.center - stretched.getBounds().center);
}

/// One of Material's special shapes as a border, for a picture. Text doesn't
/// fit in it.
@immutable
class ExpressiveMaterialShapeBorder extends OutlinedBorder {
  /// A border in the shape [shape].
  const ExpressiveMaterialShapeBorder(this.shape, {super.side});

  /// The shape.
  final ExpressiveMaterialShape shape;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  ExpressiveMaterialShapeBorder copyWith({BorderSide? side}) =>
      ExpressiveMaterialShapeBorder(shape, side: side ?? this.side);

  @override
  ExpressiveMaterialShapeBorder scale(double t) =>
      ExpressiveMaterialShapeBorder(shape, side: side.scale(t));

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is ExpressiveMaterialShapeBorder
      ? _LibraryMorphBorder(a.shape, shape, t, BorderSide.lerp(a.side, side, t))
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is ExpressiveMaterialShapeBorder
      ? _LibraryMorphBorder(shape, b.shape, t, BorderSide.lerp(side, b.side, t))
      : super.lerpTo(b, t);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      expressiveLibraryShapePath(shape, rect.deflate(side.strokeInset));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      expressiveLibraryShapePath(shape, rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(
      expressiveLibraryShapePath(shape, rect.inflate(side.strokeOffset * 0.5)),
      side.toPaint(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ExpressiveMaterialShapeBorder &&
      other.shape == shape &&
      other.side == side;

  @override
  int get hashCode => Object.hash(shape, side);
}

/// The border between two of Material's shapes.
class _LibraryMorphBorder extends OutlinedBorder {
  const _LibraryMorphBorder(this.from, this.to, this.progress, BorderSide side)
    : super(side: side);

  final ExpressiveMaterialShape from;
  final ExpressiveMaterialShape to;
  final double progress;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  _LibraryMorphBorder copyWith({BorderSide? side}) =>
      _LibraryMorphBorder(from, to, progress, side ?? this.side);

  @override
  _LibraryMorphBorder scale(double t) => copyWith(side: side.scale(t));

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    final end = b is ExpressiveMaterialShapeBorder
        ? (b.shape == from
              ? 0.0
              : b.shape == to
              ? 1.0
              : null)
        : b is _LibraryMorphBorder && b.from == from && b.to == to
        ? b.progress
        : null;
    return end == null
        ? super.lerpTo(b, t)
        : _LibraryMorphBorder(
            from,
            to,
            lerpDouble(progress, end, t)!,
            BorderSide.lerp(side, (b! as OutlinedBorder).side, t),
          );
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    // Preserve the exact endpoint paths as well as the intervening cubics.
    if (progress == 0) return expressiveLibraryShapePath(from, rect);
    if (progress == 1) return expressiveLibraryShapePath(to, rect);
    final path = Path();
    ExpressiveMorph.between(from, to).writePath(path, progress, rect.size);
    return path.shift(rect.center - path.getBounds().center);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => getOuterPath(
    rect.deflate(side.strokeInset),
    textDirection: textDirection,
  );

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(
      getOuterPath(
        rect.inflate(side.strokeOffset * .5),
        textDirection: textDirection,
      ),
      side.toPaint(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _LibraryMorphBorder &&
      from == other.from &&
      to == other.to &&
      progress == other.progress &&
      side == other.side;

  @override
  int get hashCode => Object.hash(from, to, progress, side);
}

/// The change from one of Material's shapes to another.
///
/// 0 is [from] and 1 is [to]; a spring can go a little past them. One can be
/// used by several painters at once.
class ExpressiveMorph {
  /// The change from [from] to [to]. [ExpressiveMorph.between] keeps it for the
  /// next time.
  ExpressiveMorph(this.from, this.to)
    : _morph = ExpressivePolygonMorph(
        expressiveLibraryPolygon(from),
        expressiveLibraryPolygon(to),
      );

  /// The change from [from] to [to], made once for each pair.
  factory ExpressiveMorph.between(
    ExpressiveMaterialShape from,
    ExpressiveMaterialShape to,
  ) => _shared[(from, to)] ??= ExpressiveMorph(from, to);

  static final Map<
    (ExpressiveMaterialShape, ExpressiveMaterialShape),
    ExpressiveMorph
  >
  _shared =
      <(ExpressiveMaterialShape, ExpressiveMaterialShape), ExpressiveMorph>{};

  /// The first shape.
  final ExpressiveMaterialShape from;

  /// The last shape.
  final ExpressiveMaterialShape to;
  final ExpressivePolygonMorph _morph;

  /// Writes the shape at [progress] into [into], as large as [size]. Keep the
  /// path, and use it again for the next frame.
  void writePath(Path into, double progress, Size size) =>
      _morph.writePath(into, progress, scaleX: size.width, scaleY: size.height);

  /// The curves of the shape at [progress], each as eight numbers. Meant for
  /// tests.
  List<List<double>> cubicsAt(double progress) => <List<double>>[
    for (final c in _morph.asCubics(progress))
      <double>[
        c.anchor0X,
        c.anchor0Y,
        c.control0X,
        c.control0Y,
        c.control1X,
        c.control1Y,
        c.anchor1X,
        c.anchor1Y,
      ],
  ];
}

/// Cuts a picture to a shape that changes with [progress].
class ExpressiveMorphClipper extends CustomClipper<Path> {
  /// Cuts to [morph] at [progress].
  ExpressiveMorphClipper(this.morph, this.progress) : super(reclip: progress);

  /// The change between two shapes.
  final ExpressiveMorph morph;

  /// How far the change is, from 0 to 1.
  final ValueListenable<double> progress;

  // This clipper's own path: the render object keeps the clip between
  // re-clips, so it must never be written by another consumer of [morph].
  final Path _path = Path();

  @override
  Path getClip(Size size) {
    morph.writePath(_path, progress.value, size);
    return _path;
  }

  @override
  bool shouldReclip(ExpressiveMorphClipper oldClipper) =>
      oldClipper.morph != morph || oldClipper.progress != progress;
}

/// The curves of [shape], each as eight numbers. Meant for tests.
List<List<double>> expressiveLibraryShapeCubics(
  ExpressiveMaterialShape shape,
) => <List<double>>[
  for (final c in expressiveLibraryPolygon(shape).cubics)
    <double>[
      c.anchor0X,
      c.anchor0Y,
      c.control0X,
      c.control0Y,
      c.control1X,
      c.control1Y,
      c.anchor1X,
      c.anchor1Y,
    ],
];
