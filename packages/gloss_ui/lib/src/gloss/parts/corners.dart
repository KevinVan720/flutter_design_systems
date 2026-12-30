/// Corners.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The corner for [step] in [theme]. With [at], a corner that Gloss draws at
/// that size and that grows and shrinks with the step.
double glossCorner(GlossThemeData theme, RawCorner step, [double? at]) {
  final r = theme.shapeScheme.corners.radius(step);
  if (at == null) return r;
  return r * at / GlossThemeData.defaultShapeScheme.corners.radius(step);
}

/// A corner that reaches half the shorter side of its surface:
/// [RawCorner.full].
const double glossFullCorner = 1e6;

/// The corners that [layered] gives a component whose own are [own], or null
/// when it gives none. Start is on the left; the surface's painter swaps them
/// in right-to-left.
///
/// A shape comes first, then a radius, then corner steps. A full corner follows
/// `RawCornerScale.fullMaxRadius` unless it is [alwaysRound], as for a switch
/// or a radio button.
BorderRadius? glossCornersOf(
  GlossThemeData theme,
  RawStyleOf layered,
  RawCorner own,
  TextDirection direction, {
  bool alwaysRound = false,
}) {
  final chosen = glossShapeStyle(layered);
  final shape = chosen.shape;
  if (shape != null) return _radiiOf(shape, direction);
  final radius = chosen.borderRadius;
  if (radius != null) {
    return _radiiOf(RoundedRectangleBorder(borderRadius: radius), direction);
  }
  final override = chosen.corners;
  final scale = theme.shapeScheme.corners;
  final most = alwaysRound ? null : scale.fullMaxRadius;
  if (override == null) {
    return own == RawCorner.full && most != null
        ? BorderRadius.circular(most)
        : null;
  }
  final held = override.over(RawCorners.all(own));
  Radius at(RawCorner? step) => switch (step ?? RawCorner.none) {
    RawCorner.none => Radius.zero,
    RawCorner.full => Radius.circular(most ?? glossFullCorner),
    final s => Radius.circular(scale.radius(s)),
  };
  return BorderRadius.only(
    topLeft: at(held.topStart),
    topRight: at(held.topEnd),
    bottomLeft: at(held.bottomStart),
    bottomRight: at(held.bottomEnd),
  );
}

/// The corners of a round element inside a component, as [theme] limits a full
/// corner; null leaves them round.
BorderRadius? glossRoundEnds(GlossThemeData theme) => glossCornersOf(
  theme,
  const RawStyleOf([], {}),
  RawCorner.full,
  TextDirection.ltr,
);

/// [radii] for something [by] further in, so that both curves have one centre.
/// Square corners stay square; null stays null.
BorderRadius? glossCornersInset(BorderRadius? radii, double by) {
  if (radii == null) return null;
  Radius less(Radius r) => r == Radius.zero
      ? r
      : Radius.elliptical(
          r.x >= glossFullCorner ? r.x : (r.x - by).clamp(0, double.infinity),
          r.y >= glossFullCorner ? r.y : (r.y - by).clamp(0, double.infinity),
        );
  return BorderRadius.only(
    topLeft: less(radii.topLeft),
    topRight: less(radii.topRight),
    bottomLeft: less(radii.bottomLeft),
    bottomRight: less(radii.bottomRight),
  );
}

/// The corners of a button in a row of joined buttons: [outer] at the row's
/// ends ([starts], [ends]), [own] elsewhere.
BorderRadius glossEndCorners(
  BorderRadius outer,
  Radius own, {
  required bool starts,
  required bool ends,
}) => BorderRadius.only(
  topLeft: starts ? outer.topLeft : own,
  bottomLeft: starts ? outer.bottomLeft : own,
  topRight: ends ? outer.topRight : own,
  bottomRight: ends ? outer.bottomRight : own,
);

// [shape]'s corners in a face's own frame, start on the left, or null for a
// border Gloss doesn't draw. A physical radius (left, right) keeps its side:
// right to left it is turned back, since the painter turns the face.
BorderRadius? _radiiOf(ShapeBorder shape, TextDirection direction) {
  const full = BorderRadius.all(Radius.circular(glossFullCorner));
  final BorderRadiusGeometry? radii = switch (shape) {
    StadiumBorder() || CircleBorder() => full,
    RawCornerBorder(full: true) => full,
    RawCornerBorder(:final borderRadius) => borderRadius,
    RoundedRectangleBorder(:final borderRadius) => borderRadius,
    _ => null,
  };
  if (radii == null) return null;
  if (radii is BorderRadius) {
    if (direction == TextDirection.ltr) return radii;
    return BorderRadius.only(
      topLeft: radii.topRight,
      topRight: radii.topLeft,
      bottomLeft: radii.bottomRight,
      bottomRight: radii.bottomLeft,
    );
  }
  return radii.resolve(TextDirection.ltr);
}

/// The corners of a fill [height] tall in a track with corners [inner], [gap]
/// from the track's end. Its end is round until it reaches the track's end
/// corners. Null stays null.
BorderRadius? glossFillCorners(BorderRadius? inner, double height, double gap) {
  if (inner == null) return null;
  final half = height / 2;
  final own = Radius.circular(half);
  final reach = (1 - gap / math.max(1.0, height)).clamp(0.0, 1.0);
  Radius tip(Radius r) =>
      Radius.lerp(own, Radius.circular(math.min(r.x, half)), reach)!;
  return inner.copyWith(
    topRight: tip(inner.topRight),
    bottomRight: tip(inner.bottomRight),
  );
}

/// [rect] with [corners], none larger than half the shorter side.
RRect glossCornersOutline(Rect rect, BorderRadius corners) {
  final most = rect.shortestSide / 2;
  Radius held(Radius r) => Radius.elliptical(
    r.x.clamp(0, most).toDouble(),
    r.y.clamp(0, most).toDouble(),
  );
  return RRect.fromRectAndCorners(
    rect,
    topLeft: held(corners.topLeft),
    topRight: held(corners.topRight),
    bottomLeft: held(corners.bottomLeft),
    bottomRight: held(corners.bottomRight),
  );
}

/// Clips to [radii] as a surface draws them, so that a picture stays inside its
/// card.
class GlossCornerClipper extends CustomClipper<RRect> {
  /// Clips to [radii] in [direction].
  GlossCornerClipper(this.radii, this.direction);

  /// The corners, start on the left.
  final BorderRadius radii;

  /// The reading direction.
  final TextDirection direction;

  @override
  RRect getClip(Size size) {
    final r = direction == TextDirection.ltr
        ? radii
        : BorderRadius.only(
            topLeft: radii.topRight,
            topRight: radii.topLeft,
            bottomLeft: radii.bottomRight,
            bottomRight: radii.bottomLeft,
          );
    return glossCornersOutline(Offset.zero & size, r);
  }

  @override
  bool shouldReclip(GlossCornerClipper oldClipper) =>
      oldClipper.radii != radii || oldClipper.direction != direction;
}

/// The first of the styles that sets an outline.
RawStyleOf glossShapeStyle(RawStyleOf styles) {
  for (final style in styles.layers) {
    if (style == null) continue;
    final layer = RawStyleOf([style], styles.states);
    if (layer.shape != null ||
        layer.borderRadius != null ||
        layer.corners != null) {
      return layer;
    }
  }
  return const RawStyleOf([], {});
}

/// A component's outline for a painter of its own, with its radii where it is
/// round.
OutlinedBorder? glossMould(RawStyleOf styles, GlossThemeData theme) {
  final shape = glossShapeStyle(styles).shape;
  if (theme.shapeScheme.corners.style != RawCornerStyle.round ||
      (shape != null && shape.side != BorderSide.none)) {
    return shape;
  }
  if (shape is RoundedRectangleBorder ||
      shape is StadiumBorder ||
      shape is CircleBorder) {
    return null;
  }
  return shape;
}

/// The same outline, further in.
OutlinedBorder? glossInsetMould(OutlinedBorder? shape, double inset) =>
    RawCornerBorder.maybeFrom(shape)?.inset(EdgeInsets.all(inset)) ?? shape;

/// The size limits for a control as drawn.
BoxConstraints glossConstraints(
  RawStyleOf styles, {
  Size minimum = Size.zero,
  Size maximum = Size.infinite,
}) {
  final min = styles.minimumSize ?? minimum;
  final max = styles.maximumSize ?? maximum;
  final limits = BoxConstraints(
    minWidth: math.min(min.width, max.width),
    minHeight: math.min(min.height, max.height),
    maxWidth: max.width,
    maxHeight: max.height,
  );
  final fixed = styles.fixedSize;
  return fixed == null
      ? limits
      : limits.tighten(
          width: fixed.width.isFinite ? fixed.width : null,
          height: fixed.height.isFinite ? fixed.height : null,
        );
}

/// The height of a control [height] tall at the reader's text size. All
/// controls grow by the same line of text, so they stay equal in a row.
double glossGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      GlossTheme.of(context).textTheme.body,
    );

/// The size to draw for a component that is as large as its content.
Size glossBodySize(RawStyleOf styles, Size own) =>
    glossConstraints(styles).constrain(own);

/// The tap target of a component, whatever its size.
Size glossHitSize(BuildContext context, RawStyleOf styles) {
  final targets = RawTapTargets.of(context);
  final input = targets.inputOn();
  final floor = targets.sizeFor(input);
  final standard = RawTapTargets.fallback.sizeFor(input);
  final requested = styles.tapTargetSize ?? Size.zero;
  return Size(
    math.max(standard.width, math.max(floor.width, requested.width)),
    math.max(standard.height, math.max(floor.height, requested.height)),
  );
}

/// Gives the rows in a panel the panel's outline.
class GlossGroupMould extends InheritedWidget {
  /// Gives the panel's corners, start on the left.
  const GlossGroupMould({
    super.key,
    required this.corners,
    required this.shape,
    required super.child,
  });

  /// The group's round corners.
  final BorderRadius corners;

  /// The panel's outline, where a style sets one.
  final OutlinedBorder? shape;

  /// The nearest panel's outline.
  static GlossGroupMould? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlossGroupMould>();

  @override
  bool updateShouldNotify(GlossGroupMould oldWidget) =>
      oldWidget.corners != corners || oldWidget.shape != shape;
}

/// The border an app's [styles] set for a component in error. Gloss's own
/// border doesn't change, so [errorInk] isn't used.
@Deprecated(
  'Use the style\'s side; an error no longer recolours it. '
  'This was deprecated in gloss_ui 5.2.0.',
)
BorderSide? glossStateSide(RawStyleOf styles, Color errorInk) => styles.side;
