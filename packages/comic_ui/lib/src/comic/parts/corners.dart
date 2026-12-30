// A part's own corners: the step each corner of a part takes, from its style's `corners`, drawn on the theme's corner
// scale as given. A style's `shape` wins, as given; with no override a part keeps its own outline,
// the very border it drew before.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'style_guard.dart';

/// Comic's own shape for the corners [step].
OutlinedBorder comicOwnShape(ComicThemeData t, RawCorner step) =>
    switch (step) {
      RawCorner.extraSmall => t.shapes.capsule,
      RawCorner.small => t.shapes.small,
      RawCorner.medium => t.shapes.medium,
      RawCorner.large => t.shapes.large,
      RawCorner.full => t.shapes.full,
      RawCorner.none || RawCorner.extraLarge => const RoundedRectangleBorder(),
    };

/// The shape of a component whose corners are [step]: that of [look], or else
/// [own], or else Comic's.
OutlinedBorder comicPartShape(
  ComicThemeData t,
  RawStyleOf look,
  RawCorner step, {
  OutlinedBorder? own,
}) {
  final given = look.shape;
  if (given != null) return given;
  final fallback = own ?? comicOwnShape(t, step);
  final radius = look.borderRadius;
  if (radius != null) return comicRadiusShape(fallback, radius);
  final asked = look.corners;
  if (asked == null || asked.isEmpty) return fallback;
  final mine = RawCorners.all(step);
  final held = asked.over(mine);
  if (held == mine) return fallback;
  final scale = t.shapeScheme.corners;
  if (scale.style != RawCornerStyle.round ||
      [
        held.topStart,
        held.topEnd,
        held.bottomStart,
        held.bottomEnd,
      ].contains(RawCorner.full)) {
    return scale.borderOf(held);
  }
  Radius at(RawCorner? corner) {
    final r = scale.radius(corner ?? step);
    return r <= 0 || !r.isFinite ? Radius.zero : Radius.circular(r);
  }

  return RoundedRectangleBorder(
    borderRadius: BorderRadiusDirectional.only(
      topStart: at(held.topStart),
      topEnd: at(held.topEnd),
      bottomStart: at(held.bottomStart),
      bottomEnd: at(held.bottomEnd),
    ),
  );
}

/// [own] with the corners [radius].
OutlinedBorder comicRadiusShape(
  OutlinedBorder own,
  BorderRadiusGeometry radius,
) => switch (own) {
  RoundedRectangleBorder() => own.copyWith(borderRadius: radius),
  _ =>
    (RawCornerBorder.maybeFrom(own) ?? RawCornerBorder(side: own.side))
        .copyWith(borderRadius: radius, full: false),
};

/// The shape of [look], or else [own].
///
/// With a theme [t], the `corners` of [look] are used too.
OutlinedBorder comicShapeOr(
  RawStyleOf look,
  OutlinedBorder own, [
  ComicThemeData? t,
  RawCorner step = RawCorner.none,
]) {
  final given = look.shape;
  if (given != null) return given;
  final radius = look.borderRadius;
  if (radius != null) return comicRadiusShape(own, radius);
  final corners = look.corners;
  return t == null || corners == null || corners.isEmpty
      ? own
      : comicPartShape(t, look, step, own: own);
}

/// [shape] with its corners in the page's [direction], for a box that is read
/// in another one.
OutlinedBorder comicPlacedShape(
  OutlinedBorder shape,
  TextDirection direction,
) =>
    shape is RoundedRectangleBorder &&
        shape.borderRadius is BorderRadiusDirectional
    ? shape.copyWith(borderRadius: shape.borderRadius.resolve(direction))
    : shape;

/// [comicPartShape] for each state.
WidgetStateProperty<OutlinedBorder?> comicPartShapes(
  ComicThemeData t,
  RawStyleOf look,
  RawCorner step,
) => WidgetStateProperty.resolveWith(
  (states) => comicPartShape(t, look.at(states), step),
);

/// The decoration of a bar: [own], or the shape that [look] gives it.
Decoration comicBarDecoration(
  RawStyleOf look,
  ComicThemeData t,
  BoxDecoration own,
) {
  if (!comicGivesOutline(look)) {
    return look.shadows == null ? own : own.copyWith(boxShadow: look.shadows);
  }
  final shape = comicShapeOr(look, const RoundedRectangleBorder(), t);
  return ShapeDecoration(
    color: own.color,
    shape: look.side == null ? shape : shape.copyWith(side: look.side),
    shadows: look.shadows,
  );
}
