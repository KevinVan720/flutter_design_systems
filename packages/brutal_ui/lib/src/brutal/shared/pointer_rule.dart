/// What components do when the pointer is over them.
///
/// A component with a hard shadow moves half way into it. A flat one with its
/// own border gets a thicker border, and a cell of a group gets a border inside
/// its edges. Tabs, segments and the items of a navigation bar don't change.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';
import 'keyed_row.dart';
import 'outside.dart';

/// Whether [states] say that the pointer is over a component that is enabled
/// and not pressed.
bool brutalPointed(Set<WidgetState> states) =>
    states.contains(WidgetState.hovered) &&
    !states.contains(WidgetState.disabled) &&
    !states.contains(WidgetState.pressed);

/// How far a component has moved into its shadow in these [states]: all the way
/// while pressed, and half way with the pointer over it.
double brutalTravel(Set<WidgetState> states) =>
    states.contains(WidgetState.disabled)
    ? 0
    : states.contains(WidgetState.pressed)
    ? 1
    : states.contains(WidgetState.hovered)
    ? 0.5
    : 0;

/// A cell with a bar along its lower edge while it has the keyboard focus, or a
/// border while the pointer is over it, unless [pointer] is false.
///
/// The border follows the corners of the group ([BrutalRowsIn]).
class BrutalCellMark extends StatelessWidget {
  /// A cell in these [states].
  const BrutalCellMark(
    this.states, {
    super.key,
    required this.focus,
    required this.ink,
    this.pointer = true,
    required this.child,
  });

  /// The states of the cell.
  final Set<WidgetState> states;

  /// The colour of the bar for the keyboard focus.
  final Color focus;

  /// The colour of the border under the pointer.
  final Color ink;

  /// Whether the cell changes under the pointer.
  final bool pointer;

  /// The cell.
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: states.contains(WidgetState.focused)
        ? BrutalInsetFocusPainter(focus)
        : pointer && brutalPointed(states)
        ? BrutalKeyedRowPainter.within(context, ink)
        : null,
    child: child,
  );
}

/// An [AnimatedBrutalSurface] for a flat box with a border, such as a field, a
/// chip or a checkbox. Under the pointer the border gets thicker towards the
/// outside, so that the content keeps its place.
class BrutalRuledSurface extends StatelessWidget {
  /// A surface with [child] that changes to [decoration], in these [states].
  const BrutalRuledSurface({
    super.key,
    required this.states,
    required this.decoration,
    this.motion,
    this.clipBehavior = Clip.none,
    this.child,
  });

  /// The states of the component.
  final Set<WidgetState> states;

  /// How it looks.
  final BrutalSurfaceDecoration decoration;

  /// The animation; null uses [BrutalMotion.press].
  final RawMotion? motion;

  /// Whether [child] is cut to the shape of the surface, as
  /// [BrutalSurface.clipBehavior].
  final Clip clipBehavior;

  /// The content.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final width = decoration.borderWidth ?? theme.borderWidth;
    final corners = decoration.corners;
    return CustomPaint(
      foregroundPainter:
          brutalPointed(states) && decoration.border.a > 0 && width > 0
          ? BrutalHeavyRulePainter(
              color: decoration.border,
              width: width,
              shape:
                  decoration.shape ??
                  (corners == null
                      ? null
                      : theme.cornerScale.borderOf(corners)) ??
                  theme.shape,
              direction: Directionality.of(context),
            )
          : null,
      child: AnimatedBrutalSurface(
        decoration: decoration,
        motion: motion,
        clipBehavior: clipBehavior,
        child: child,
      ),
    );
  }
}

/// Draws a second border around a box: [width] wide in [color], in its [shape],
/// or square when that is null.
class BrutalHeavyRulePainter extends CustomPainter {
  /// A border of this [width] and [color].
  BrutalHeavyRulePainter({
    required this.color,
    required this.width,
    this.shape,
    this.direction = TextDirection.ltr,
  });

  /// The colour of the border.
  final Color color;

  /// The width of the border.
  final double width;

  /// The shape of the box.
  final OutlinedBorder? shape;

  /// The text direction for the [shape].
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shaped = shape;
    if (shaped == null) {
      canvas.drawRect(
        box.inflate(width / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = color,
      );
      return;
    }
    // The band between the two outlines, filled by the even-odd rule.
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(brutalOutside(shaped, box, width, direction), Offset.zero)
        ..addPath(
          shaped.getOuterPath(box, textDirection: direction),
          Offset.zero,
        ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(BrutalHeavyRulePainter old) =>
      old.color != color ||
      old.width != width ||
      old.shape != shape ||
      old.direction != direction;
}
