/// Borders that keep a space inside them, and borders that fit inside another
/// one.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

/// A border that also keeps a space inside it, for a shape whose corners reach
/// into the content.
///
/// ```dart
/// const border = ExpressiveContentBorder(
///   ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.cookie6Sided),
///   inset: 12,
/// );
/// ```
@immutable
class ExpressiveContentBorder extends OutlinedBorder {
  /// Adds the space [inset] inside [outline].
  const ExpressiveContentBorder(
    this.outline, {
    required this.inset,
    super.side,
  });

  /// The shape that is drawn.
  final OutlinedBorder outline;

  /// The space inside it, on top of the component's padding.
  final double inset;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(inset + side.strokeInset);

  @override
  ExpressiveContentBorder copyWith({BorderSide? side}) =>
      ExpressiveContentBorder(outline, inset: inset, side: side ?? this.side);

  @override
  ExpressiveContentBorder scale(double t) => ExpressiveContentBorder(
    outline.scale(t) as OutlinedBorder,
    inset: inset * t,
    side: side.scale(t),
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is ExpressiveContentBorder
      ? ExpressiveContentBorder(
          ShapeBorder.lerp(a.outline, outline, t) as OutlinedBorder,
          inset: lerpDouble(a.inset, inset, t)!,
          side: BorderSide.lerp(a.side, side, t),
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is ExpressiveContentBorder ? b.lerpFrom(this, t) : super.lerpTo(b, t);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      outline.getOuterPath(rect, textDirection: textDirection);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => outline
      .copyWith(side: side)
      .getInnerPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      outline
          .copyWith(side: side)
          .paint(canvas, rect, textDirection: textDirection);

  @override
  bool operator ==(Object other) =>
      other is ExpressiveContentBorder &&
      other.outline == outline &&
      other.inset == inset &&
      other.side == side;

  @override
  int get hashCode => Object.hash(outline, inset, side);
}

/// A border [inset] inside another one, with corners that fit it.
@immutable
class ExpressiveInsetBorder extends OutlinedBorder {
  /// A border [inset] inside [outer].
  const ExpressiveInsetBorder(this.outer, {required this.inset, super.side})
    : assert(inset >= 0);

  /// The border around it.
  final OutlinedBorder outer;

  /// The space between the two borders.
  final double inset;

  OutlinedBorder get _outline => outer is ExpressiveContentBorder
      ? (outer as ExpressiveContentBorder).outline
      : outer;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  ExpressiveInsetBorder copyWith({BorderSide? side}) =>
      ExpressiveInsetBorder(outer, inset: inset, side: side ?? this.side);

  @override
  ExpressiveInsetBorder scale(double t) => ExpressiveInsetBorder(
    outer.scale(t) as OutlinedBorder,
    inset: inset * t,
    side: side.scale(t),
  );

  Path _path(Rect rect, double distance, TextDirection? direction) => _outline
      .copyWith(side: BorderSide(width: distance))
      .getInnerPath(rect.inflate(inset), textDirection: direction);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, inset, textDirection);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, inset + side.strokeInset, textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(
      _path(rect, inset - side.strokeOffset / 2, textDirection),
      side.toPaint(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ExpressiveInsetBorder &&
      other.outer == outer &&
      other.inset == inset &&
      other.side == side;

  @override
  int get hashCode => Object.hash(outer, inset, side);
}
