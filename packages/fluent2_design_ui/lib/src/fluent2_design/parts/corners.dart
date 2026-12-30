// How Fluent 2's parts read an app's per-part corners: a style's
// `corners` over the part's own, drawn in the theme's corner scale.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../styled.dart';
import '../theme.dart';

/// [corners] with [own] for those it doesn't name; null when it names none.
RawCorners? fluent2PartCorners(
  Fluent2ThemeData t,
  RawCorners? corners,
  RawCorner own,
) {
  if (corners == null || corners.isEmpty) return null;
  return corners.over(RawCorners.all(own));
}

/// The outline with [corners], and [own] for those it doesn't name; null when
/// it names none.
OutlinedBorder? fluent2CornersOutline(
  Fluent2ThemeData t,
  RawCorners? corners,
  RawCorner own,
) {
  final drawn = fluent2PartCorners(t, corners, own);
  return drawn == null ? null : t.shapeScheme.corners.borderOf(drawn);
}

/// The outline with [radius] in the theme's corner style; null when [radius] is
/// null.
OutlinedBorder? fluent2RadiusOutline(
  Fluent2ThemeData t,
  BorderRadiusGeometry? radius,
) => radius == null
    ? null
    : RawCornerBorder(style: t.shapeScheme.corners.style, borderRadius: radius);

/// [outer] for something that lies [by] inside it, with corners that follow the
/// outer ones.
OutlinedBorder fluent2Within(OutlinedBorder outer, EdgeInsetsGeometry by) =>
    RawCornerBorder.maybeFrom(outer)?.inset(by) ?? outer;

/// The radius of a fully round end at [height], limited by the scale's
/// `fullMaxRadius`.
double fluent2RoundEnd(RawCornerScale corners, double height) =>
    math.min(height / 2, corners.fullMaxRadius ?? double.infinity);

/// The radius of [step] in the theme at [height].
Radius fluent2StepRadius(Fluent2ThemeData t, RawCorner? step, double height) =>
    switch (step) {
      null || RawCorner.none => Radius.zero,
      RawCorner.full => Radius.circular(
        fluent2RoundEnd(t.shapeScheme.corners, height),
      ),
      _ => Radius.circular(t.shapeScheme.corners.radius(step)),
    };

/// [corners] as radii at [height]; a corner whose flag is false is square.
BorderRadiusDirectional fluent2CornerRadii(
  Fluent2ThemeData t,
  RawCorners corners,
  double height, {
  bool topStart = true,
  bool topEnd = true,
  bool bottomStart = true,
  bool bottomEnd = true,
}) => BorderRadiusDirectional.only(
  topStart: topStart
      ? fluent2StepRadius(t, corners.topStart, height)
      : Radius.zero,
  topEnd: topEnd ? fluent2StepRadius(t, corners.topEnd, height) : Radius.zero,
  bottomStart: bottomStart
      ? fluent2StepRadius(t, corners.bottomStart, height)
      : Radius.zero,
  bottomEnd: bottomEnd
      ? fluent2StepRadius(t, corners.bottomEnd, height)
      : Radius.zero,
);

/// Reads a component's corners from its style.
extension Fluent2CornerReading on Fluent2StyleOf {
  /// The outline a style asks for: its `shape`, or else its `borderRadius`, or
  /// else its `corners`, with [own] for those it doesn't name. Null when it
  /// asks for none.
  OutlinedBorder? outline(Fluent2ThemeData t, RawCorner own) {
    final drawn =
        shape ??
        fluent2RadiusOutline(t, borderRadius) ??
        fluent2CornersOutline(t, corners, own);
    if (drawn != null) return drawn;
    return layers.any((l) => l?.corners != null || l?.borderRadius != null)
        ? t.shapeScheme.corners.border(own)
        : null;
  }

  /// The corners a style asks for, with [own] for those it doesn't name. Null
  /// when it asks for none or sets a `shape` or a `borderRadius`.
  RawCorners? partCorners(Fluent2ThemeData t, RawCorner own) =>
      shape != null || borderRadius != null
      ? null
      : fluent2PartCorners(t, corners, own);
}

/// The corners for something that lies [by] inside [outer].
BorderRadius fluent2InnerRadii(
  BorderRadiusGeometry outer,
  double by,
  TextDirection direction,
) {
  final r = outer.resolve(direction);
  Radius less(Radius x) => Radius.elliptical(
    x.x - by > 0 ? x.x - by : 0,
    x.y - by > 0 ? x.y - by : 0,
  );
  return BorderRadius.only(
    topLeft: less(r.topLeft),
    topRight: less(r.topRight),
    bottomLeft: less(r.bottomLeft),
    bottomRight: less(r.bottomRight),
  );
}
