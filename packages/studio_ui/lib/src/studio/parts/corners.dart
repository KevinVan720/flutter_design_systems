/// The corners that a style gives a component, also one made of several buttons.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';

/// The corner radii of [shape], or null when it is no rounded rectangle, as a bevel, which [StudioDecoration.shape]
/// draws. [own] is the component's own radius.
BorderRadiusGeometry? studioRadiiOf(ShapeBorder? shape, double own) =>
    switch (shape) {
      StadiumBorder() || CircleBorder() => _full,
      RawCornerBorder(
        style: RawCornerStyle.round,
        full: true,
        :final maxRadius,
      ) =>
        _fullTo(maxRadius),
      RawCornerBorder(style: RawCornerStyle.round, :final borderRadius) =>
        borderRadius,
      RoundedRectangleBorder(:final borderRadius) => borderRadius,
      ContinuousRectangleBorder(:final borderRadius) => borderRadius,
      _ => null,
    };

// The radii any border with corners gives (a bevel's, a corner border's of any style), for a part made of several
// keys, whose joins stay Studio's: its outer corners take them, cut in the theme's corner style.
BorderRadiusGeometry? _anyRadii(ShapeBorder? shape) =>
    studioRadiiOf(shape, 0) ??
    switch (shape) {
      RawCornerBorder(full: true, :final maxRadius) => _fullTo(maxRadius),
      RawCornerBorder(:final borderRadius) => borderRadius,
      BeveledRectangleBorder(:final borderRadius) => borderRadius,
      _ => null,
    };

const _full = BorderRadius.all(Radius.circular(double.infinity));

BorderRadiusGeometry _fullTo(double? most) =>
    most == null ? _full : BorderRadius.all(Radius.circular(most));

/// The corner radii that suit Studio at a component whose own radius is [own], from [StudioThemeData.shapeLimits]. It
/// is for an app that sets corners itself; Studio's components don't use it.
RawBand studioBandOf(double own) {
  const limits = StudioThemeData.shapeLimits;
  if (own <= 0) return RawBand(0, limits.extraSmall.max);
  final scale = StudioThemeData.defaultShapeScheme.corners;
  final steps = [
    (scale.extraSmall, limits.extraSmall),
    (scale.small, limits.small),
    (scale.medium, limits.medium),
    (scale.large, limits.large),
    (scale.extraLarge, limits.extraLarge),
  ];
  var best = steps.first;
  for (final step in steps) {
    if ((own - step.$1).abs() <= (own - best.$1).abs()) best = step;
  }
  return best.$2;
}

/// The outer corners that the style [frame] gives a component made of several buttons, or null when it gives none.
///
/// A `shape` comes first, then `borderRadius`, then `corners`.
BorderRadiusDirectional? studioOuterCorners(
  StudioThemeData theme,
  RawStyleOf frame,
  double radius,
  TextDirection direction,
) {
  final radii =
      _anyRadii(frame.shape) ??
      (frame.shape == null ? frame.borderRadius : null);
  if (radii != null) return _directional(radii, direction);
  final corners = frame.corners;
  if (corners == null) return null;
  final face = StudioDecoration(
    fill: const Color(0x00000000),
    fillLow: const Color(0x00000000),
    depth: StudioDepth.level,
    radius: radius,
    corners: corners,
  ).resolveCorners(theme);
  return _directional(face.borderRadius!, direction);
}

/// The corners of one button in a component whose outer corners are [outer]. A button at the start or the end follows
/// them, [inset] further in; the others have the radius [own].
BorderRadiusDirectional studioKeyCorners(
  BorderRadiusDirectional outer,
  double own, {
  required double inset,
  required bool starts,
  required bool ends,
}) {
  Radius less(Radius r) => Radius.elliptical(
    (r.x - inset).clamp(0, double.infinity),
    (r.y - inset).clamp(0, double.infinity),
  );
  final mine = Radius.circular(own);
  return BorderRadiusDirectional.only(
    topStart: starts ? less(outer.topStart) : mine,
    bottomStart: starts ? less(outer.bottomStart) : mine,
    topEnd: ends ? less(outer.topEnd) : mine,
    bottomEnd: ends ? less(outer.bottomEnd) : mine,
  );
}

/// A shape with [radii], where a corner is never larger than half of the shorter side.
class StudioCornerShape extends ShapeBorder {
  /// A shape with [radii].
  const StudioCornerShape(this.radii);

  /// The radii of the corners.
  final BorderRadiusGeometry radii;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(studioCornerRect(rect, radii, textDirection));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(studioCornerRect(rect, radii, textDirection));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => StudioCornerShape(radii * t);

  @override
  bool operator ==(Object other) =>
      other is StudioCornerShape && other.radii == radii;

  @override
  int get hashCode => radii.hashCode;
}

/// [rect] with [radii], where a corner is never larger than half of the shorter side.
RRect studioCornerRect(
  Rect rect,
  BorderRadiusGeometry radii,
  TextDirection? direction,
) {
  final r = radii.resolve(direction ?? TextDirection.ltr);
  final most = rect.shortestSide / 2;
  Radius held(Radius c) =>
      Radius.elliptical(c.x.clamp(0, most), c.y.clamp(0, most));
  return RRect.fromRectAndCorners(
    rect,
    topLeft: held(r.topLeft),
    topRight: held(r.topRight),
    bottomLeft: held(r.bottomLeft),
    bottomRight: held(r.bottomRight),
  );
}

/// The shadow of a component, with [color] and [side] when given. Its corners are [radii], or [own] when the app gives
/// none.
Decoration studioShadowed({
  required BorderRadiusGeometry? radii,
  required BorderRadiusGeometry own,
  Color? color,
  required List<BoxShadow> shadows,
  BorderSide? side,
}) => side != null
    ? RawShapeDecoration(
        color: color,
        shape: RoundedRectangleBorder(borderRadius: radii ?? own, side: side),
        shadows: shadows,
      )
    : radii == null
    ? RawBoxDecoration(color: color, borderRadius: own, boxShadow: shadows)
    : RawShapeDecoration(
        color: color,
        shape: StudioCornerShape(radii),
        shadows: shadows,
      );

/// Cuts the content of a component to [radii], where a corner is never larger than half of the shorter side.
class StudioCornerClipper extends CustomClipper<RRect> {
  /// A clipper for [radii].
  StudioCornerClipper(this.radii, this.direction);

  /// The radii of the corners.
  final BorderRadiusGeometry radii;

  /// The text direction, for corners at the start and the end.
  final TextDirection direction;

  @override
  RRect getClip(Size size) =>
      studioCornerRect(Offset.zero & size, radii, direction);

  @override
  bool shouldReclip(StudioCornerClipper oldClipper) =>
      oldClipper.radii != radii || oldClipper.direction != direction;
}

BorderRadiusDirectional _directional(
  BorderRadiusGeometry radii,
  TextDirection direction,
) {
  if (radii is BorderRadiusDirectional) return radii;
  final r = radii.resolve(direction);
  final ltr = direction == TextDirection.ltr;
  return BorderRadiusDirectional.only(
    topStart: ltr ? r.topLeft : r.topRight,
    topEnd: ltr ? r.topRight : r.topLeft,
    bottomStart: ltr ? r.bottomLeft : r.bottomRight,
    bottomEnd: ltr ? r.bottomRight : r.bottomLeft,
  );
}
