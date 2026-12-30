// What a pointer does to a moulded part, said in depth as every state is: a face swells off the wall, and a hollow
// that is itself the control (a box's socket, a field's well, a switch's slot) goes part of the way to its focus.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'inner_shade.dart';
import 'relief.dart';

/// How strong the shadow is under the mouse, as a share of the one for the keyboard focus.
const double neumorphicHoverSwell = .6;

/// How much deeper a recessed surface gets under the mouse, as a share of what it gets with the keyboard focus.
const double neumorphicHoverDepth = .45;

/// Draws the wider shadow of a raised surface under the mouse, round [shape] and not over it. [amount], from 0 to 1,
/// fades it in and out, and a smaller [reach] is for a small surface.
void neumorphicPaintHoverSwell(
  Canvas canvas,
  Path shape,
  NeumorphicColors c, {
  double amount = 1,
  double reach = 1,
  NeumorphicReliefDepth elevation = const NeumorphicReliefDepth(),
}) {
  if (amount <= 0) return;
  final d = math.max(elevation.depth, .75) * reach;
  final share = amount * neumorphicHoverSwell;
  final shade = c.shadowDeep;
  // The lit side as the keyboard's lift lights it: light mode's white, and in dark mode the wall lit toward its ink.
  final lit = c.dark
      ? Color.lerp(c.background, c.text, .7)!
      : const Color(0xFFFFFFFF);
  // In dark mode the shade is lost on the wall and a wide light reads as a glow, so the lit side comes in close under
  // the edge and carries the swell: a soft lip, wider and fainter than the lift's crisp one.
  final (reachLit, blurLit, alphaLit) = c.dark
      ? (4.0, 9.0, .85)
      : (7.0, 16.0, 1.0);
  neumorphicPaintAround(canvas, shape, [
    (
      c.lit(const Offset(9, 9)) * d,
      shade.withValues(alpha: math.min(1, shade.a * 1.5) * share),
      9 * d,
    ),
    (
      c.lit(Offset(-reachLit, -reachLit)) * d,
      lit.withValues(alpha: alphaLit * share),
      blurLit * d / 2,
    ),
  ]);
}

/// Draws the wider shadow under the mouse for a surface with the outline [border]; null unless [states] say that the
/// mouse is over it and that it isn't pressed, disabled or focused.
CustomPainter? neumorphicPointerSwell(
  NeumorphicThemeData t,
  OutlinedBorder border,
  Set<WidgetState> states, {
  double reach = 1,
}) =>
    states.contains(WidgetState.hovered) &&
        !states.contains(WidgetState.pressed) &&
        !states.contains(WidgetState.focused) &&
        !states.contains(WidgetState.disabled)
    ? _Swell(t.colors, t.reliefDepth, border, reach)
    : null;

class _Swell extends CustomPainter {
  const _Swell(this.c, this.elevation, this.border, this.reach);
  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final OutlinedBorder border;
  final double reach;

  @override
  void paint(Canvas canvas, Size size) => neumorphicPaintHoverSwell(
    canvas,
    border.neumorphicPath(Offset.zero & size),
    c,
    reach: reach,
    elevation: elevation,
  );

  @override
  bool shouldRepaint(_Swell old) =>
      old.c != c ||
      old.elevation != elevation ||
      old.border != border ||
      old.reach != reach;
}

/// Tells the widgets inside a button, a row or a card that it shows the mouse by itself, so that their recessed
/// surfaces don't change as well.
class NeumorphicSwellingFace extends InheritedWidget {
  /// Tells [child] whether the widget round it shows the mouse.
  const NeumorphicSwellingFace({
    super.key,
    required this.swells,
    required super.child,
  });

  /// Whether the widget shows the mouse.
  final bool swells;

  /// Whether the nearest widget round [context] shows the mouse; false without one.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<NeumorphicSwellingFace>()
          ?.swells ??
      false;

  @override
  bool updateShouldNotify(NeumorphicSwellingFace oldWidget) =>
      oldWidget.swells != swells;
}
