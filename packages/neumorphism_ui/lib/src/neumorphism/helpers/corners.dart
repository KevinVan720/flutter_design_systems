// An app's per-part corners: a style's `borderRadius` or `corners` over a part's own outline, each corner drawn as
// given at the theme's scale. A style's `shape` wins over both, and `borderRadius` over `corners`.
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import '../shapes.dart';
import '../theme.dart';

/// A style that keeps a component's own corners, such as those of the track of a slider.
const NeumorphicStyle neumorphicOwnCorners = NeumorphicStyle(
  corners: WidgetStatePropertyAll(RawCorners()),
);

/// The outline of a component: the shape of [look] or else [own], with the corners of [look].
OutlinedBorder neumorphicCut(
  BuildContext context,
  RawStyleOf look,
  OutlinedBorder own,
) =>
    look.shape ??
    neumorphicRadii(own, look.borderRadius) ??
    neumorphicCornered(context, own, look.corners);

/// The outline of a round button in a theme whose round ends have a small radius; null for a circle.
OutlinedBorder? neumorphicHeldKey(NeumorphicThemeData t) =>
    (t.shapeScheme.corners.fullMaxRadius ?? _end) < _end
    ? t.shapes.capsule
    : null;

/// The outline of a track in which a knob moves: with round ends, unless the theme has square ones.
OutlinedBorder neumorphicTrack(NeumorphicThemeData t) {
  final most = t.shapeScheme.corners.fullMaxRadius ?? _end;
  return most > 0 && most < _end
      ? const NeumorphicStadiumBorder(maxRadius: _end)
      : t.shapes.capsule;
}

// Half of a control's height: what a round end reaches in the look's own scale.
const double _end = 24;

/// The outline [own] with the corners [radii]; null without them.
OutlinedBorder? neumorphicRadii(
  OutlinedBorder own,
  BorderRadiusGeometry? radii,
) => radii == null
    ? null
    : switch (own) {
        NeumorphicCellBorder() => own,
        _ => NeumorphicRoundedBorder(side: own.side, borderRadius: radii),
      };

/// The outline [own] with [corners], each with its radius from the theme. A corner that is null stays as it is, and so
/// do a circle and a cell of a group.
OutlinedBorder neumorphicCornered(
  BuildContext context,
  OutlinedBorder own,
  RawCorners? corners,
) {
  if (corners == null || corners.isEmpty) return own;
  final t = NeumorphicTheme.of(context);
  final scale = t.shapeScheme.corners;
  final RawCorner step;
  final double at;
  switch (own) {
    case NeumorphicRoundedBorder(:final radius, borderRadius: null):
      step = _stepOf(t.shapes, radius);
      at = radius;
    case NeumorphicStadiumBorder(:final maxRadius):
      step = RawCorner.full;
      at = maxRadius;
    default:
      // A circle is the part (a round key, a switch's knob): no corners to step. A bank's cell follows its bank.
      return own;
  }
  final all = corners.over(RawCorners.all(step));
  if (all.isUniform) {
    // The part's own step keeps the part's own radius (a chip's, a well's), so only a step given moves it.
    final k = all.topStart!;
    if (k == step) return own;
    if (k == RawCorner.full) {
      return NeumorphicStadiumBorder(
        side: own.side,
        maxRadius: scale.fullMaxRadius ?? at,
      );
    }
    return NeumorphicRoundedBorder(side: own.side, radius: scale.radius(k));
  }
  Radius r(RawCorner k) => Radius.circular(
    k == step
        ? at
        : k == RawCorner.full
        ? scale.fullMaxRadius ?? double.infinity
        : scale.radius(k),
  );
  return NeumorphicRoundedBorder(
    side: own.side,
    borderRadius: BorderRadiusDirectional.only(
      topStart: r(all.topStart!),
      topEnd: r(all.topEnd!),
      bottomStart: r(all.bottomStart!),
      bottomEnd: r(all.bottomEnd!),
    ),
  );
}

// The step a part's own [radius] stands at: the scale's step it equals (a chip's and a well's move with the control's),
// else the nearest.
RawCorner _stepOf(NeumorphicShapes s, double radius) {
  final steps = <(double, RawCorner)>[
    (s.control, RawCorner.medium),
    (s.chip, RawCorner.medium),
    (s.well, RawCorner.medium),
    (s.cap, RawCorner.small),
    (s.slab, RawCorner.large),
    (s.least, RawCorner.extraSmall),
  ];
  for (final (r, step) in steps) {
    if (r == radius) return step;
  }
  var best = steps.first;
  for (final x in steps) {
    if ((x.$1 - radius).abs() < (best.$1 - radius).abs()) best = x;
  }
  return best.$2;
}
