import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:ui_core/ui_core.dart' show RawCornerScale;

import 'helpers/inner_shade.dart' show neumorphicRound;
import 'theme.dart' show NeumorphicRadii;

/// The base of Neumorphism's outlines: [NeumorphicRoundedBorder], [NeumorphicStadiumBorder] and
/// [NeumorphicCircleBorder].
///
/// ```dart
/// final border = const NeumorphicCircleBorder().fit(const Size.square(40));
/// final padding = border.dimensions;
/// ```
abstract class NeumorphicBorder extends OutlinedBorder {
  /// An outline with the line [side].
  const NeumorphicBorder({super.side});

  RRect _outline(Rect rect, [TextDirection? textDirection]);

  /// This outline for a surface of [size], so that its [dimensions] are right. Only a circle needs this.
  NeumorphicBorder fit(Size size) => this;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      neumorphicRound(_outline(rect, textDirection));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      neumorphicRound(_outline(rect, textDirection).deflate(side.strokeInset));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawRRect(
      _outline(rect, textDirection).inflate(side.strokeOffset / 2),
      side.toPaint(),
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is NeumorphicBorder ? _blend(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is NeumorphicBorder ? _blend(this, b, t) : super.lerpTo(b, t);

  static NeumorphicBorder _blend(
    NeumorphicBorder a,
    NeumorphicBorder b,
    double t,
  ) {
    if (t == 0) return a;
    if (t == 1) return b;
    final side = BorderSide.lerp(a.side, b.side, t);
    if (a is NeumorphicRoundedBorder && b is NeumorphicRoundedBorder) {
      if (a.borderRadius == null && b.borderRadius == null) {
        return NeumorphicRoundedBorder(
          radius: lerpDouble(a.radius, b.radius, t)!,
          side: side,
        );
      }
      return NeumorphicRoundedBorder(
        radius: lerpDouble(a.radius, b.radius, t)!,
        borderRadius: BorderRadiusGeometry.lerp(a._corners, b._corners, t),
        side: side,
      );
    }
    if (a is NeumorphicStadiumBorder && b is NeumorphicStadiumBorder) {
      return NeumorphicStadiumBorder._(
        maxRadius: lerpDouble(a.maxRadius, b.maxRadius, t)!,
        end: lerpDouble(a._end, b._end, t),
        side: side,
      );
    }
    if (a is NeumorphicCircleBorder && b is NeumorphicCircleBorder) {
      return NeumorphicCircleBorder(
        diameter: lerpDouble(a.diameter, b.diameter, t)!,
        side: side,
      );
    }
    return _RoundedBlend(a, b, t, side);
  }
}

double _cut(double radius) => radius * (1 - math.sqrt(.5));

/// An outline with round corners: [radius] for all of them, or a [borderRadius] with one for each. A corner is never
/// rounder than half the shortest side.
///
/// ```dart
/// const NeumorphicRoundedBorder(
///   borderRadius: BorderRadiusDirectional.only(topStart: Radius.circular(20), bottomEnd: Radius.circular(8)),
/// )
/// ```
class NeumorphicRoundedBorder extends NeumorphicBorder {
  /// Corners with [radius], or with [borderRadius] if it is given.
  const NeumorphicRoundedBorder({
    super.side,
    this.radius = 12,
    this.borderRadius,
  }) : assert(radius >= 0);

  /// The radius of every corner, unless there is a [borderRadius].
  final double radius;

  /// The radius of each corner; null uses [radius].
  final BorderRadiusGeometry? borderRadius;

  BorderRadiusGeometry get _corners =>
      borderRadius ?? BorderRadius.circular(radius);

  // The roundest corner, for the room a rectangular child keeps inside the corners.
  double get _largest {
    final r = borderRadius?.resolve(TextDirection.ltr);
    if (r == null) return radius;
    return [
      r.topLeft,
      r.topRight,
      r.bottomLeft,
      r.bottomRight,
    ].map((x) => math.max(x.x, x.y)).reduce(math.max);
  }

  @override
  EdgeInsetsGeometry get dimensions =>
      EdgeInsets.all(_cut(_largest.isFinite ? _largest : 0) + side.strokeInset);

  @override
  RRect _outline(Rect rect, [TextDirection? textDirection]) {
    final most = rect.shortestSide / 2;
    final given = borderRadius;
    if (given == null) {
      return RRect.fromRectAndRadius(
        rect,
        Radius.circular(math.min(radius, most)),
      );
    }
    final r = given.resolve(textDirection ?? TextDirection.ltr);
    Radius cap(Radius x) =>
        Radius.elliptical(math.min(x.x, most), math.min(x.y, most));
    return RRect.fromRectAndCorners(
      rect,
      topLeft: cap(r.topLeft),
      topRight: cap(r.topRight),
      bottomLeft: cap(r.bottomLeft),
      bottomRight: cap(r.bottomRight),
    );
  }

  @override
  NeumorphicRoundedBorder copyWith({
    BorderSide? side,
    double? radius,
    BorderRadiusGeometry? borderRadius,
  }) => NeumorphicRoundedBorder(
    side: side ?? this.side,
    radius: radius ?? this.radius,
    borderRadius: radius != null && borderRadius == null
        ? null
        : borderRadius ?? this.borderRadius,
  );

  @override
  NeumorphicRoundedBorder scale(double t) => NeumorphicRoundedBorder(
    side: side.scale(t),
    radius: radius * math.max(0, t),
    borderRadius: borderRadius == null ? null : borderRadius! * math.max(0, t),
  );

  @override
  bool operator ==(Object other) =>
      other is NeumorphicRoundedBorder &&
      other.side == side &&
      other.radius == radius &&
      other.borderRadius == borderRadius;

  @override
  int get hashCode => Object.hash(side, radius, borderRadius);
}

/// An outline with round ends, for a control with one line of text. The radius is at most [maxRadius], so that a large
/// text still has space.
///
/// ```dart
/// const NeumorphicStadiumBorder(maxRadius: 24)
/// ```
class NeumorphicStadiumBorder extends NeumorphicBorder {
  /// Round ends with a radius of at most [maxRadius].
  const NeumorphicStadiumBorder({super.side, this.maxRadius = 24})
    : _given = null,
      assert(maxRadius >= 0);

  const NeumorphicStadiumBorder._({
    super.side,
    required this.maxRadius,
    required double? end,
  }) : _given = end;

  // The theme's own pill, whose words keep clear of the end one line has: 24 at most, half of a control's height. The
  // cap is for enlarged text, and a scale made rounder raises it, but no pill is bigger for that.
  const NeumorphicStadiumBorder._ofTheme(this.maxRadius)
    : _given = maxRadius < 24 ? maxRadius : 24;

  /// The largest radius of the ends.
  final double maxRadius;

  // The end the content keeps clear of, where it isn't [maxRadius].
  final double? _given;
  double get _end => _given ?? maxRadius;

  @override
  EdgeInsetsGeometry get dimensions =>
      EdgeInsets.all(_cut(_end) + side.strokeInset);

  @override
  RRect _outline(Rect rect, [TextDirection? textDirection]) =>
      RRect.fromRectAndRadius(
        rect,
        Radius.circular(math.min(maxRadius, rect.shortestSide / 2)),
      );

  @override
  NeumorphicStadiumBorder copyWith({BorderSide? side, double? maxRadius}) =>
      NeumorphicStadiumBorder._(
        side: side ?? this.side,
        maxRadius: maxRadius ?? this.maxRadius,
        end: maxRadius == null ? _given : null,
      );

  @override
  NeumorphicStadiumBorder scale(double t) => NeumorphicStadiumBorder._(
    side: side.scale(t),
    maxRadius: maxRadius * math.max(0, t),
    end: _given == null ? null : _given * math.max(0, t),
  );

  @override
  bool operator ==(Object other) =>
      other is NeumorphicStadiumBorder &&
      other.side == side &&
      other.maxRadius == maxRadius &&
      other._end == _end;

  @override
  int get hashCode => Object.hash(side, maxRadius, _end);
}

/// The outline of a chip in a field, which keeps its height with rounder ends. Not exported.
NeumorphicStadiumBorder neumorphicChipPill(double maxRadius) =>
    NeumorphicStadiumBorder._(
      maxRadius: maxRadius,
      end: math.min(maxRadius, 16),
    );

/// A circle, for a square surface. Call [fit] with the size of the surface before you use the [dimensions].
///
/// ```dart
/// const NeumorphicCircleBorder(diameter: 48)
/// ```
class NeumorphicCircleBorder extends NeumorphicBorder {
  /// A circle for a surface with [diameter].
  const NeumorphicCircleBorder({super.side, this.diameter = 48})
    : assert(diameter >= 0);

  /// The diameter, from which the [dimensions] come.
  final double diameter;

  @override
  EdgeInsetsGeometry get dimensions =>
      EdgeInsets.all(_cut(diameter / 2) + side.strokeInset);

  @override
  NeumorphicCircleBorder fit(Size size) =>
      copyWith(diameter: size.shortestSide);

  @override
  RRect _outline(Rect rect, [TextDirection? textDirection]) =>
      RRect.fromRectAndRadius(
        Rect.fromCircle(center: rect.center, radius: rect.shortestSide / 2),
        Radius.circular(rect.shortestSide / 2),
      );

  @override
  NeumorphicCircleBorder copyWith({BorderSide? side, double? diameter}) =>
      NeumorphicCircleBorder(
        side: side ?? this.side,
        diameter: diameter ?? this.diameter,
      );

  @override
  NeumorphicCircleBorder scale(double t) => NeumorphicCircleBorder(
    side: side.scale(t),
    diameter: diameter * math.max(0, t),
  );

  @override
  bool operator ==(Object other) =>
      other is NeumorphicCircleBorder &&
      other.side == side &&
      other.diameter == diameter;

  @override
  int get hashCode => Object.hash(side, diameter);
}

class _RoundedBlend extends NeumorphicBorder {
  const _RoundedBlend(this.a, this.b, this.t, BorderSide side)
    : super(side: side);
  final NeumorphicBorder a, b;
  final double t;

  @override
  RRect _outline(Rect rect, [TextDirection? textDirection]) => RRect.lerp(
    a._outline(rect, textDirection),
    b._outline(rect, textDirection),
    t,
  )!;

  @override
  EdgeInsetsGeometry get dimensions =>
      EdgeInsetsGeometry.lerp(a.dimensions, b.dimensions, t)!;

  @override
  NeumorphicBorder fit(Size size) =>
      _RoundedBlend(a.fit(size), b.fit(size), t, side);

  @override
  NeumorphicBorder copyWith({BorderSide? side}) =>
      _RoundedBlend(a, b, t, side ?? this.side);

  @override
  ShapeBorder scale(double factor) => _RoundedBlend(
    a.scale(factor) as NeumorphicBorder,
    b.scale(factor) as NeumorphicBorder,
    t,
    side.scale(factor),
  );

  @override
  bool operator ==(Object other) =>
      other is _RoundedBlend &&
      other.a == a &&
      other.b == b &&
      other.t == t &&
      other.side == side;

  @override
  int get hashCode => Object.hash(a, b, t, side);
}

/// The outline of one cell in a group, such as a row on a card. At the edge of the group, its corners follow those of
/// [bank]; beside another cell they are square.
///
/// ```dart
/// // The middle of three equal cells, 100 wide, in a 300 x 48 capsule bank.
/// NeumorphicCellBorder(
///   bank: const NeumorphicStadiumBorder(),
///   reach: const EdgeInsets.only(left: 100, right: 100),
/// )
/// ```
class NeumorphicCellBorder extends OutlinedBorder {
  /// A cell in a group with the outline [bank], which goes [reach] further than the cell on each side.
  const NeumorphicCellBorder({
    super.side,
    required this.bank,
    this.reach = EdgeInsets.zero,
    this.frame = 0,
    this.joins = 0,
  }) : assert(frame >= 0),
       assert(joins >= 0);

  /// The outline of the whole group.
  final OutlinedBorder bank;

  /// How much further the group goes than the cell, on each side.
  final EdgeInsets reach;

  /// The space between the outline of the group and the cell, such as for the line at its edge.
  final double frame;

  /// The rectangle of the group, round a cell in [rect].
  Rect bankRect(Rect rect) => Rect.fromLTRB(
    rect.left - reach.left,
    rect.top - reach.top,
    rect.right + reach.right,
    rect.bottom + reach.bottom,
  );

  /// The radius of the corners beside another cell; 0 makes them square.
  final double joins;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final outline = bankRect(rect).deflate(frame);
    final Path cut;
    if (joins <= 0) {
      cut = Path()..addRect(rect);
    } else {
      // Where the bank runs on past the cell, the cell's own edge, rounded; where the cell is on the bank's edge, the
      // bank's, whose own corner is the rounder.
      cut = Path()
        ..addRRect(
          RRect.fromLTRBR(
            reach.left > frame ? rect.left : outline.left,
            reach.top > frame ? rect.top : outline.top,
            reach.right > frame ? rect.right : outline.right,
            reach.bottom > frame ? rect.bottom : outline.bottom,
            Radius.circular(joins),
          ),
        );
    }
    return Path.combine(
      PathOperation.intersect,
      NeumorphicShapes.inset(
        bank,
        frame,
      ).getOuterPath(outline, textDirection: textDirection),
      cut,
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => inset(
    side.strokeInset,
  ).getOuterPath(rect.deflate(side.strokeInset), textDirection: textDirection);

  /// This cell, smaller by [by] on each side, or larger if [by] is negative.
  NeumorphicCellBorder inset(double by) =>
      copyWith(bank: NeumorphicShapes.inset(bank, by));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    final half = side.strokeInset - side.width / 2;
    canvas.drawPath(
      inset(half)
          .getOuterPath(rect.deflate(half), textDirection: textDirection),
      side.toPaint(),
    );
  }

  @override
  NeumorphicCellBorder copyWith({
    BorderSide? side,
    OutlinedBorder? bank,
    EdgeInsets? reach,
    double? frame,
    double? joins,
  }) => NeumorphicCellBorder(
    side: side ?? this.side,
    bank: bank ?? this.bank,
    reach: reach ?? this.reach,
    frame: frame ?? this.frame,
    joins: joins ?? this.joins,
  );

  @override
  NeumorphicCellBorder scale(double t) => NeumorphicCellBorder(
    side: side.scale(t),
    bank: bank.scale(t) as OutlinedBorder,
    reach: reach * t,
    frame: frame * t,
    joins: joins * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is NeumorphicCellBorder
      ? NeumorphicCellBorder(
          side: BorderSide.lerp(a.side, side, t),
          bank: OutlinedBorder.lerp(a.bank, bank, t)!,
          reach: EdgeInsets.lerp(a.reach, reach, t)!,
          frame: lerpDouble(a.frame, frame, t)!,
          joins: lerpDouble(a.joins, joins, t)!,
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is NeumorphicCellBorder ? b.lerpFrom(this, t) : super.lerpTo(b, t);

  @override
  bool operator ==(Object other) =>
      other is NeumorphicCellBorder &&
      other.side == side &&
      other.bank == bank &&
      other.reach == reach &&
      other.frame == frame &&
      other.joins == joins;

  @override
  int get hashCode => Object.hash(side, bank, reach, frame, joins);
}

/// Neumorphism's outlines with the corner radii of a theme, for components of your own. Read them from
/// [NeumorphicThemeData.shapes].
///
/// ```dart
/// final well = NeumorphicTheme.of(context).shapes.corner(NeumorphicTheme.of(context).shapes.well);
/// ```
@immutable
class NeumorphicShapes {
  /// The outlines with [corners].
  const NeumorphicShapes(this.corners);

  /// The corner radii of the theme.
  final RawCornerScale corners;

  /// The smallest radius of a surface.
  double get least => corners.extraSmall;

  /// The radius of a button inside a group, and of a small mark.
  double get cap => corners.small;

  /// The radius of a button, a field or a picture.
  double get control => corners.medium;

  /// The radius of a chip.
  double get chip => math.max(
    least,
    control - (NeumorphicRadii.control - NeumorphicRadii.chip),
  );

  /// The radius of a recessed area, such as the one round a chart, and of a group of buttons.
  double get well => control + (NeumorphicRadii.well - NeumorphicRadii.control);

  /// The radius of a card, a menu or a sheet.
  double get slab => corners.large;

  /// An outline with the radius [step].
  NeumorphicRoundedBorder corner(double step) =>
      NeumorphicRoundedBorder(radius: step);

  /// An outline with round ends, such as for a slider, a chip or a badge.
  OutlinedBorder get capsule =>
      NeumorphicStadiumBorder._ofTheme(corners.fullMaxRadius ?? 24);

  @override
  bool operator ==(Object other) =>
      other is NeumorphicShapes && other.corners == corners;

  @override
  int get hashCode => corners.hashCode;

  /// A circle, such as for a radio button or an avatar.
  NeumorphicCircleBorder circle([double diameter = 48]) =>
      NeumorphicCircleBorder(diameter: diameter);

  /// The outline that is [gap] outside [border], with corners that fit it. A square corner stays square.
  static OutlinedBorder outset(OutlinedBorder border, double gap) =>
      inset(border, -gap);

  /// The outline that is [inset] inside [border], with corners that fit it but are never smaller than [least]. A square
  /// corner stays square.
  static OutlinedBorder inset(
    OutlinedBorder border,
    double inset, {
    double least = NeumorphicRadii.least,
  }) {
    if (border is NeumorphicCellBorder) return border.inset(inset);
    if (border is NeumorphicRoundedBorder) {
      final corners = border.borderRadius;
      if (corners != null) {
        return border.copyWith(borderRadius: _moved(corners, inset, least));
      }
      return border.radius == 0
          ? border
          : border.copyWith(radius: _least(border.radius, inset, least));
    }
    if (border is NeumorphicStadiumBorder) {
      return border.maxRadius == 0
          ? border
          : NeumorphicStadiumBorder._(
              side: border.side,
              maxRadius: _least(border.maxRadius, inset, least),
              end: border._given == null
                  ? null
                  : _least(border._given, inset, least),
            );
    }
    if (border is NeumorphicCircleBorder) {
      return border.copyWith(
        diameter: math.max(0, border.diameter - 2 * inset),
      );
    }
    if (border is RoundedRectangleBorder) {
      return border.copyWith(
        borderRadius: _moved(border.borderRadius, inset, least),
      );
    }
    return border;
  }

  /// The outline inside [outer], smaller by [inset] on each side, with corners that fit it. A small corner becomes
  /// square, where `NeumorphicShapes.inset` keeps it round.
  ///
  /// ```dart
  /// final cell = NeumorphicShapes.nested(const NeumorphicRoundedBorder(radius: 12), 4);
  /// ```
  static OutlinedBorder nested(OutlinedBorder outer, double inset) =>
      NeumorphicShapes.inset(outer, inset, least: 0);

  // Corner by corner: a square corner stays square, a rounded one moves by [inset] around its centre.
  static BorderRadiusGeometry _moved(
    BorderRadiusGeometry corners,
    double inset,
    double least,
  ) {
    Radius move(Radius x) => x == Radius.zero
        ? x
        : Radius.elliptical(
            _least(x.x, inset, least),
            _least(x.y, inset, least),
          );
    return switch (corners) {
      BorderRadiusDirectional(
        :final topStart,
        :final topEnd,
        :final bottomStart,
        :final bottomEnd,
      ) =>
        BorderRadiusDirectional.only(
          topStart: move(topStart),
          topEnd: move(topEnd),
          bottomStart: move(bottomStart),
          bottomEnd: move(bottomEnd),
        ),
      _ => () {
        final r = corners.resolve(TextDirection.ltr);
        return BorderRadius.only(
          topLeft: move(r.topLeft),
          topRight: move(r.topRight),
          bottomLeft: move(r.bottomLeft),
          bottomRight: move(r.bottomRight),
        );
      }(),
    };
  }

  /// The [radius] smaller by [inset], but not below [least].
  static double _least(double radius, double inset, double least) => inset <= 0
      ? radius - inset
      : math.max(radius - inset, math.min(radius, least));
}
