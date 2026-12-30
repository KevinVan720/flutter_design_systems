import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// The surface of a flat component, such as a row, a tab or a day, in its
/// [states]: none usually, a low one under the mouse or with the keyboard
/// focus, and a recessed one while it is pressed. On a recessed surface, give
/// the colour of that surface as [ground].
ClaySurfaceDecoration clayMound(
  ClayColors c,
  Set<WidgetState> states, {
  required double radius,
  Color? color,
  Color? ground,
  BorderSide? edge,
  OutlinedBorder? shape,
}) {
  if (states.contains(WidgetState.pressed)) {
    final night = c.brightness == Brightness.dark;
    final well = ClaySurfaceDecoration.well(
      c,
      color: ground == null
          ? null
          : night
          ? Color.lerp(ground, c.risen, 0.32)
          : Color.lerp(ground, c.shadeOf(ground), 0.12),
      radius: radius,
    );
    // In dark mode its lip catches four times the light: the well is as dark
    // as clay gets, so its shade has nothing darker to reach for.
    return well.copyWith(
      shape: shape,
      shadeOpacity: well.shadeOpacity * 1.3,
      lightOpacity: night
          ? math.min(1, well.lightOpacity * 4)
          : well.lightOpacity,
      side: edge,
    );
  }
  final up = ClaySurfaceDecoration.flat(
    c,
    color: color ?? Color.lerp(c.risen, c.well, 0.5),
    radius: radius,
  ).copyWith(shape: shape);
  if (!states.contains(WidgetState.hovered) &&
      !states.contains(WidgetState.focused)) {
    // Level with the ground and unseen, so the mound grows out of it.
    return up.copyWith(
      color: up.color.withValues(alpha: 0),
      elevation: 0,
      lightOpacity: 0,
      shadeOpacity: 0,
      shadowOpacity: 0,
      side: edge?.copyWith(color: edge.color.withValues(alpha: 0)),
    );
  }
  // Half a raised part's height: lower, its shadow is too soft to find.
  return up.copyWith(elevation: 0.5, lift: 1, side: edge);
}

/// [states] without the mouse, for options side by side, such as tabs, which
/// don't change under it.
Set<WidgetState> clayStill(Set<WidgetState> states) =>
    states.difference(const {WidgetState.hovered});
