/// The corners of a component.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'styled.dart';

/// The radius of a [step] in [t], for all four corners.
///
/// ```dart
/// ledgerStep(context.ledgerTheme, RawCorner.medium)
/// ```
BorderRadius ledgerStep(LedgerThemeData t, RawCorner step) {
  final scale = t.shapeScheme.corners;
  return BorderRadius.all(
    step == RawCorner.full
        ? Radius.circular(scale.fullMaxRadius ?? _round)
        : _radius(scale, step),
  );
}

/// The corners of a component: those of its style, or else [step].
///
/// With [start], [end] or [bottom] false the style doesn't change that side,
/// for a surface that is joined to another one there.
///
/// ```dart
/// ledgerRadius(t, LedgerStyleOf([style, t.components.slip], states), RawCorner.medium)
/// ```
BorderRadiusGeometry ledgerRadius(
  LedgerThemeData t,
  RawStyleOf so,
  RawCorner step, {
  bool start = true,
  bool end = true,
  bool bottom = true,
}) => ledgerRadiusOf(
  t,
  so,
  RawCorners.all(step),
  start: start,
  end: end,
  bottom: bottom,
);

/// As [ledgerRadius], for corners that aren't all the same.
BorderRadiusGeometry ledgerRadiusOf(
  LedgerThemeData t,
  RawStyleOf so,
  RawCorners base, {
  bool start = true,
  bool end = true,
  bool bottom = true,
}) {
  final shape = so.shape;
  if (shape != null) return ledgerCorners(shape) ?? BorderRadius.zero;
  final radius = so.borderRadius;
  if (radius != null) return radius;
  final given = so.corners;
  final mine = given == null || (start && end && bottom)
      ? given
      : RawCorners(
          topStart: start ? given.topStart : null,
          bottomStart: start && bottom ? given.bottomStart : null,
          topEnd: end ? given.topEnd : null,
          bottomEnd: end && bottom ? given.bottomEnd : null,
        );
  final held = mine?.over(base) ?? base;
  final steps = [
    held.topStart ?? RawCorner.none,
    held.topEnd ?? RawCorner.none,
    held.bottomStart ?? RawCorner.none,
    held.bottomEnd ?? RawCorner.none,
  ];
  if (steps.toSet().length == 1) return ledgerStep(t, steps.first);
  final scale = t.shapeScheme.corners;
  // A box's corner knows no size: a round corner beside ones that aren't
  // reaches half a finger's 40 dp (the scale's fullMaxRadius when it gives
  // one), half the height of a control at its floor.
  Radius at(RawCorner step) => step == RawCorner.full
      ? Radius.circular(scale.fullMaxRadius ?? _beside)
      : _radius(scale, step);
  return BorderRadiusDirectional.only(
    topStart: at(steps[0]),
    topEnd: at(steps[1]),
    bottomStart: at(steps[2]),
    bottomEnd: at(steps[3]),
  );
}

/// As [ledgerRadius], but with the radius [own] where the style gives none.
///
/// ```dart
/// ledgerOwnRadius(t, LedgerStyleOf([style], const {}), RawCorner.full, BorderRadius.circular(9))
/// ```
BorderRadiusGeometry ledgerOwnRadius(
  LedgerThemeData t,
  RawStyleOf so,
  RawCorner step,
  BorderRadiusGeometry own,
) => ledgerGivesCorners(so) ? ledgerRadius(t, so, step) : own;

/// Whether a style sets `shape`, `borderRadius` or `corners`.
bool ledgerGivesCorners(RawStyleOf so) =>
    so.shape != null || so.borderRadius != null || so.corners != null;

/// [radius] for a surface that is [by] inside the first one.
///
/// ```dart
/// ledgerInset(BorderRadius.circular(999), 3, TextDirection.ltr)
/// ```
BorderRadius ledgerInset(
  BorderRadiusGeometry radius,
  double by,
  TextDirection direction,
) {
  final r = radius.resolve(direction);
  Radius less(Radius c) =>
      Radius.elliptical(math.max(0, c.x - by), math.max(0, c.y - by));
  return BorderRadius.only(
    topLeft: less(r.topLeft),
    topRight: less(r.topRight),
    bottomLeft: less(r.bottomLeft),
    bottomRight: less(r.bottomRight),
  );
}

/// The corners of a surface that is [inset] inside one with the corners
/// [outer]; [own] replaces them.
///
/// ```dart
/// ledgerNested(BorderRadius.circular(12), 2, TextDirection.ltr)
/// ```
BorderRadiusGeometry ledgerNested(
  BorderRadiusGeometry outer,
  double inset,
  TextDirection direction, {
  OutlinedBorder? own,
}) {
  if (own != null) return ledgerCorners(own) ?? BorderRadius.zero;
  return ledgerInset(outer, inset, direction);
}

// A step's radius, square for none (full is the callers').
Radius _radius(RawCornerScale scale, RawCorner step) => switch (step) {
  RawCorner.none || RawCorner.full => Radius.zero,
  _ => Radius.circular(scale.radius(step)),
};

// Larger than any face's half height: every corner round.
const double _round = 999;

// Half the 40 dp a finger's target stands.
const double _beside = 20;
