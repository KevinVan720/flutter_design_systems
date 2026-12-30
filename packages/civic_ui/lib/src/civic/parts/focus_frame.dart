import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'paint.dart';
import 'spring.dart';

/// The focus ring for something without a text, such as an image.
class CivicFocusFrame extends StatelessWidget {
  /// [child] with a focus ring when [shown].
  const CivicFocusFrame({
    super.key,
    required this.shown,
    this.shape = const RoundedRectangleBorder(),
    required this.child,
  });

  /// Whether the ring is shown.
  final bool shown;

  /// The shape.
  final OutlinedBorder shape;

  /// The content.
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
