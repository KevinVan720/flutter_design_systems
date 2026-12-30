/// Minimal's corners: the shape that each kind of component draws.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:ui_core/ui_core.dart';

/// The corners each kind of component has, from `MinimalThemeData.shapeScheme`.
///
/// | step | radius | used by |
/// |---|---|---|
/// | [mark] | 4 | checkboxes, tags, keys of a shortcut |
/// | [small] | 8 | buttons, fields, selects |
/// | [medium] | 10 | cards, menus, banners |
/// | [large] | 14 | dialogs, bottom sheets |
/// | [pill] | round ends | chips, count badges |
///
/// With a radius of 0 all of them are square. Radios, avatars and status dots
/// stay round. A component's style can set its own `corners` or `shape`.
///
/// ```dart
/// final softer = MinimalThemeData.standard().copyWith(
///   shapeScheme: const MinimalShapes(radius: 12).scheme,
/// );
/// ```
@immutable
class MinimalShapes with Diagnosticable {
  /// Every step from one [radius]; Minimal's own is 8.
  const MinimalShapes({this.radius = 8}) : assert(radius >= 0), _corners = null;

  /// The steps of [scheme].
  MinimalShapes.of(RawShapeScheme scheme)
    : radius = scheme.corners.small,
      _corners = scheme.corners;

  /// Minimal's own corners.
  static const MinimalShapes look = MinimalShapes();

  /// The radius of the small step.
  final double radius;

  final RawCornerScale? _corners;

  /// The radius of each step. From a [radius] they are 4 less for the smallest,
  /// then 2, 6 and 10 more; 0 makes all of them square.
  RawCornerScale get corners =>
      _corners ??
      (radius == 0
          ? const RawCornerScale(
              extraSmall: 0,
              small: 0,
              medium: 0,
              large: 0,
              extraLarge: 0,
            )
          : RawCornerScale(
              extraSmall: math.max(0, radius - 4),
              small: radius,
              medium: radius + 2,
              large: radius + 6,
              extraLarge: radius + 10,
            ));

  /// These corners for `MinimalThemeData.shapeScheme`.
  RawShapeScheme get scheme => RawShapeScheme(corners: corners);

  static OutlinedBorder _at(double r) => RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(math.max(0, r))),
  );

  /// Checkboxes, tags and the keys of a shortcut.
  OutlinedBorder get mark => _at(corners.extraSmall);

  /// Buttons, fields, selects and steppers.
  OutlinedBorder get small => _at(corners.small);

  /// Cards, list sections, menus, toasts and the command palette.
  OutlinedBorder get medium => _at(corners.medium);

  /// Dialogs and bottom sheets.
  OutlinedBorder get large => _at(corners.large);

  /// Whether every corner is square: the small step is 0.
  bool get square => corners.small == 0;

  /// Chips and count badges: round ends, no rounder than
  /// [RawCornerScale.fullMaxRadius].
  OutlinedBorder get pill => switch (corners.fullMaxRadius) {
    _ when square => _at(0),
    null => const StadiumBorder(),
    final most => _at(most),
  };

  /// The shape of [step].
  OutlinedBorder at(RawCorner step) => switch (step) {
    RawCorner.none => _at(0),
    RawCorner.extraSmall => mark,
    RawCorner.small => small,
    RawCorner.medium => medium,
    RawCorner.large => large,
    RawCorner.extraLarge => _at(corners.extraLarge),
    RawCorner.full => pill,
  };

  /// The corner radius of [shape], at its top start; [fullRadius] for round
  /// ends, 0 for a shape it doesn't know.
  static double radiusOf(ShapeBorder? shape) => switch (shape) {
    RoundedRectangleBorder(:final borderRadius) ||
    BeveledRectangleBorder(:final borderRadius) ||
    ContinuousRectangleBorder(:final borderRadius) ||
    RoundedSuperellipseBorder(:final borderRadius) ||
    RawCornerBorder(
      :final borderRadius,
    ) => borderRadius.resolve(TextDirection.ltr).topLeft.x,
    StadiumBorder() || CircleBorder() => fullRadius,
    _ => 0,
  };

  /// A radius large enough for round ends.
  static const double fullRadius = 999;

  /// [shape] with its corners [inset] px smaller, for something inside a frame.
  /// A shape it doesn't know, or one with round ends, stays the same.
  static OutlinedBorder inset(OutlinedBorder shape, double inset) {
    BorderRadiusGeometry less(BorderRadiusGeometry r) {
      final c = r.resolve(TextDirection.ltr);
      Radius s(Radius x) =>
          Radius.elliptical(math.max(0, x.x - inset), math.max(0, x.y - inset));
      return BorderRadius.only(
        topLeft: s(c.topLeft),
        topRight: s(c.topRight),
        bottomLeft: s(c.bottomLeft),
        bottomRight: s(c.bottomRight),
      );
    }

    return switch (shape) {
      final RawCornerBorder s => s.inset(EdgeInsets.all(inset)),
      final RoundedRectangleBorder s => s.copyWith(
        borderRadius: less(s.borderRadius),
      ),
      final BeveledRectangleBorder s => s.copyWith(
        borderRadius: less(s.borderRadius),
      ),
      final ContinuousRectangleBorder s => s.copyWith(
        borderRadius: less(s.borderRadius),
      ),
      final RoundedSuperellipseBorder s => s.copyWith(
        borderRadius: less(s.borderRadius),
      ),
      _ => shape,
    };
  }

  /// A copy with another [radius].
  MinimalShapes copyWith({double? radius}) =>
      MinimalShapes(radius: radius ?? this.radius);

  /// Between [a] and [b] at [t].
  static MinimalShapes lerp(MinimalShapes a, MinimalShapes b, double t) {
    if (identical(a, b)) return a;
    if (a._corners == null && b._corners == null) {
      return MinimalShapes(radius: a.radius + (b.radius - a.radius) * t);
    }
    return MinimalShapes.of(RawShapeScheme.lerp(a.scheme, b.scheme, t));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MinimalShapes && other.corners == corners;

  @override
  int get hashCode => corners.hashCode;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('radius', radius, defaultValue: 8))
      ..add(
        DiagnosticsProperty<RawCornerScale>(
          'corners',
          _corners,
          defaultValue: null,
        ),
      );
  }
}
