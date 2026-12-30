// Keyboard focus on a wide part (a list's row, a disclosure, a tree's row, a
// table's row, a carousel): the two brass end lines run most of its height
// and a hair wider than a key's, so two marks a row's width apart read at a
// glance. Still slim, still inside its ends, never round it.
import 'package:flutter/widgets.dart';

import 'paint.dart';
import 'spring_value.dart';
import 'theme.dart';

/// How high the focus lines of a wide component are, as a part of its height.
const double lacquerWideLinesReach = 0.84;

/// The width of the focus lines of a wide component.
const double lacquerWideLinesStroke = 2;

/// Draws the focus lines of a wide component, as far as [t] shows them.
class LacquerWideLines extends CustomPainter {
  /// Lines in [color], [inset] from the two ends.
  const LacquerWideLines(this.color, this.t, {this.inset = 5});

  /// Their colour.
  final Color color;

  /// How much of them shows, from 0 to 1.
  final double t;

  /// How far they are from the two ends.
  final double inset;

  @override
  void paint(Canvas canvas, Size size) => lacquerPaintEndLines(
    canvas,
    Offset.zero & size,
    color,
    t,
    inset: inset,
    stroke: lacquerWideLinesStroke,
    reach: lacquerWideLinesReach,
  );

  @override
  bool shouldRepaint(LacquerWideLines old) =>
      old.color != color || old.t != t || old.inset != inset;
}

/// Shows the focus on a wide [child]: a line at its start and one at its end.
class LacquerWideFocusLines extends StatelessWidget {
  /// Shows the lines on [child] while [focused].
  const LacquerWideFocusLines({
    super.key,
    required this.focused,
    required this.child,
  });

  /// Whether it has the keyboard focus.
  final bool focused;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = LacquerTheme.of(context).colors.accent;
    return LacquerSpringValue(
      value: focused ? 1 : 0,
      spring: LacquerMotion.of(context).focusSpring,
      spatial: false,
      child: child,
      builder: (context, t, child) => CustomPaint(
        foregroundPainter: LacquerWideLines(color, t, inset: 0),
        child: child,
      ),
    );
  }
}
