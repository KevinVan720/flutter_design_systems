import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'paint.dart';
import 'spring.dart';

/// The focus of a part with no words to lay on the yellow plate (a card without
/// a title, a block of code): an ink edge inside [shape]'s outline and the
/// yellow ring outside it.
class CivicFocusFrame extends StatelessWidget {
  /// Frames [child] while [shown].
  const CivicFocusFrame({
    super.key,
    required this.shown,
    this.shape = const RoundedRectangleBorder(),
    required this.child,
  });

  /// Whether the part shows its focus.
  final bool shown;

  /// The part's outline.
  final OutlinedBorder shape;

  /// The part.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    // Its ring is square round a square corner, which Flutter's own borders
    // round by the ring's width.
    final outline = RawCornerBorder.maybeFrom(shape) ?? shape;
    return CivicSpringValue(
      value: shown ? 1 : 0,
      role: CivicMotionRole.focus,
      effects: true,
      child: child,
      builder: (context, focus, child) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: outline.copyWith(
            side: BorderSide(
              color: t.focus.withValues(alpha: focus.clamp(0.0, 1.0)),
              width: CivicMetrics.focusRing,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
          ),
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: shape.copyWith(
              side: BorderSide(
                color: t.onFocus.withValues(alpha: focus.clamp(0.0, 1.0)),
                width: CivicMetrics.edge,
              ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
