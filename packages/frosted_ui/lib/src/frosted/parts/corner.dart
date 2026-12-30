import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The corners of components with round ends, as buttons, chips and search
/// fields. A theme can limit them (`RawCornerScale.fullMaxRadius`). A switch, a
/// slider, a progress bar, a radio button and an avatar are always round.
extension FrostedRoundEnds on FrostedThemeData {
  /// The corner radius of a component for which [half] its height would be
  /// round.
  double roundEnd(double half) =>
      math.min(half, shapeScheme.corners.fullMaxRadius ?? half);

  /// The shape of [FrostedCorners.full] when the theme limits it, or null when
  /// it doesn't.
  OutlinedBorder? get heldRoundEnds {
    final corners = shapeScheme.corners;
    final most = corners.fullMaxRadius;
    if (most == null) return null;
    if (corners.style != RawCornerStyle.round) {
      return corners.border(RawCorner.full);
    }
    return RoundedRectangleBorder(borderRadius: BorderRadius.circular(most));
  }
}

/// The corner radius of [border], for what is drawn with a radius; null when it
/// has no single one. For a stadium or a circle it is half the [height].
double? frostedCornerOf(OutlinedBorder border, {double height = 0}) =>
    switch (border) {
      RoundedRectangleBorder(:final borderRadius) ||
      RoundedSuperellipseBorder(:final borderRadius) ||
      BeveledRectangleBorder(
        :final borderRadius,
      ) => borderRadius.resolve(TextDirection.ltr).topLeft.x,
      ContinuousRectangleBorder(:final borderRadius) =>
        borderRadius.resolve(TextDirection.ltr).topLeft.x / 2.3,
      StadiumBorder() || CircleBorder() => height / 2,
      _ => null,
    };

/// The step of Frosted's scale whose radius is nearest to that of [border].
RawCorner frostedStepOf(OutlinedBorder border) {
  if (border is StadiumBorder || border is CircleBorder) return RawCorner.full;
  final r = frostedCornerOf(border) ?? 0;
  if (r <= 0) return RawCorner.none;
  const steps = [
    (RawCorner.extraSmall, 6.0),
    (RawCorner.small, 10.0),
    (RawCorner.medium, 12.0),
    (RawCorner.large, 18.0),
    (RawCorner.extraLarge, 22.0),
  ];
  var best = steps.first;
  for (final s in steps) {
    if ((s.$2 - r).abs() < (best.$2 - r).abs()) best = s;
  }
  return best.$1;
}

/// The corners of [border] as a [BorderRadius].
BorderRadius frostedRadiusOf(OutlinedBorder border, {double height = 0}) =>
    BorderRadius.circular(frostedCornerOf(border, height: height) ?? 0);
