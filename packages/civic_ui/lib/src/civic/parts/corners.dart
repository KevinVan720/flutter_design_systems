/// The shapes of the components.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'style_slots.dart' show civicGivesOutline;

/// The shape from the style [so], or the corners of [step] when it sets none.
OutlinedBorder civicShape(
  CivicThemeData t,
  RawStyleOf so,
  RawCorner step, {
  BorderSide side = BorderSide.none,
  bool start = true,
  bool end = true,
}) => civicShapeOf(
  t,
  so,
  RawCorners.all(step),
  side: side,
  start: start,
  end: end,
);

/// As [civicShape], with a separate step for every corner in [base].
OutlinedBorder civicShapeOf(
  CivicThemeData t,
  RawStyleOf so,
  RawCorners base, {
  BorderSide side = BorderSide.none,
  bool start = true,
  bool end = true,
  bool bottom = true,
}) {
  final whole = start && end && bottom;
  final shape = so.shape;
  if (shape != null) {
    final seamed = whole
        ? shape
        : civicSeamed(shape, start: start, end: end, bottom: bottom);
    return side == BorderSide.none ? seamed : seamed.copyWith(side: side);
  }
  if (so.borderRadius case final radius?) {
    final given = RoundedRectangleBorder(borderRadius: radius, side: side);
    return whole
        ? given
        : civicSeamed(given, start: start, end: end, bottom: bottom);
  }
  final given = so.corners;
  final own = given == null || (start && end && bottom)
      ? given
      : RawCorners(
          topStart: start ? given.topStart : null,
          bottomStart: start && bottom ? given.bottomStart : null,
          topEnd: end ? given.topEnd : null,
          bottomEnd: end && bottom ? given.bottomEnd : null,
        );
  final held = own == null ? base : own.over(base);
  return t.shapeScheme.corners.borderOf(held, side: side);
}

/// The shape of a field; null when it is square.
///
/// It is square with Civic's own corners, and gets round when the theme's small
/// corners are larger than 4.
OutlinedBorder? civicFieldOutline(
  CivicThemeData t,
  RawStyleOf so, {
  required double most,
}) {
  if (civicGivesOutline(so)) return civicShape(t, so, RawCorner.none);
  final corners = t.shapeScheme.corners;
  final own = CivicThemeData.defaultShapeScheme.corners.small;
  final radius = math.min(
    math.min(corners.small, 2 * (corners.small - own)),
    most,
  );
  return radius <= 0
      ? null
      : corners.copyWith(small: radius).border(RawCorner.small);
}

/// The shape of a checkbox of size [side]; null when it is square.
OutlinedBorder? civicBoxOutline(CivicThemeData t, RawStyleOf so, double side) {
  if (!civicGivesOutline(so)) return civicFieldOutline(t, so, most: side / 4);
  double held(double step) => math.min(step, side / 3);
  final corners = t.shapeScheme.corners;
  return civicShape(
    t.copyWith(
      shapeScheme: t.shapeScheme.copyWith(
        corners: corners.copyWith(
          extraSmall: held(corners.extraSmall),
          small: held(corners.small),
          medium: held(corners.medium),
          large: held(corners.large),
          extraLarge: held(corners.extraLarge),
        ),
      ),
    ),
    so,
    RawCorner.none,
  );
}

/// The shape of a list or a calendar that a field opens.
OutlinedBorder civicFieldPanelOutline(CivicThemeData t, RawStyleOf field) {
  final corners = t.shapeScheme.corners;
  final given = civicGivesOutline(field)
      ? RawCornerBorder.maybeFrom(civicShape(t, field, RawCorner.none))
      : null;
  final radius = given == null
      ? 0.0
      : given.full
      ? corners.large
      : math.min(
          given.borderRadius.resolve(TextDirection.ltr).topLeft.x,
          corners.large,
        );
  return corners
      .copyWith(small: math.max(corners.small, radius))
      .border(RawCorner.small);
}

/// [shape] with square corners where another component is joined.
OutlinedBorder civicSeamed(
  OutlinedBorder shape, {
  bool start = true,
  bool end = true,
  bool bottom = true,
}) {
  BorderRadiusDirectional cut(BorderRadiusGeometry radius) {
    final d = switch (radius) {
      final BorderRadiusDirectional d => d,
      _ => () {
        final b = radius.resolve(TextDirection.ltr);
        return BorderRadiusDirectional.only(
          topStart: b.topLeft,
          topEnd: b.topRight,
          bottomStart: b.bottomLeft,
          bottomEnd: b.bottomRight,
        );
      }(),
    };
    return BorderRadiusDirectional.only(
      topStart: start ? d.topStart : Radius.zero,
      bottomStart: start && bottom ? d.bottomStart : Radius.zero,
      topEnd: end ? d.topEnd : Radius.zero,
      bottomEnd: end && bottom ? d.bottomEnd : Radius.zero,
    );
  }

  return switch (shape) {
    RoundedRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: cut(borderRadius),
    ),
    BeveledRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: cut(borderRadius),
    ),
    ContinuousRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: cut(borderRadius),
    ),
    RoundedSuperellipseBorder(:final borderRadius) => shape.copyWith(
      borderRadius: cut(borderRadius),
    ),
    RawCornerBorder(full: false, :final borderRadius) => shape.copyWith(
      borderRadius: cut(borderRadius),
    ),
    // Radii past half its height draw as its round ends.
    StadiumBorder() => RoundedRectangleBorder(
      side: shape.side,
      borderRadius: cut(const BorderRadius.all(Radius.circular(1e4))),
    ),
    _ => shape,
  };
}
