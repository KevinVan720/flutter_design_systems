import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'face.dart';

/// The background of a control while a mouse is over it.
class LedgerPointerWash extends StatelessWidget {
  /// The background of [child] in [states].
  const LedgerPointerWash({
    required this.states,
    required this.borderRadius,
    required this.child,
    super.key,
  });

  /// How far the background goes to the text colour.
  static const double depth = LedgerImpression.pressed * 2 / 3;

  /// Whether a mouse is over a control in [states] that isn't pressed or
  /// disabled.
  static bool shows(Set<WidgetState> states) =>
      states.contains(WidgetState.hovered) &&
      !states.contains(WidgetState.pressed) &&
      !states.contains(WidgetState.disabled);

  /// The states of the control.
  final Set<WidgetState> states;

  /// The corners of the background.
  final BorderRadiusGeometry borderRadius;

  /// The control.
  final Widget child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>('borderRadius', borderRadius),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ink = context.ledgerTheme.textPrimary;
    final corners = borderRadius.resolve(Directionality.of(context));
    return LedgerEase(
      value: shows(states) ? depth : 0,
      builder: (context, depth, child) => CustomPaint(
        painter: depth > 0
            ? _Wash(ink.withValues(alpha: ink.a * depth), corners)
            : null,
        child: child,
      ),
      child: child,
    );
  }
}

/// Tells a [LedgerPressable] that what it holds shows a mouse over it by
/// itself.
class LedgerOwnPointerAnswer extends InheritedWidget {
  /// Marks [child] as showing it by itself.
  const LedgerOwnPointerAnswer({required super.child, super.key});

  /// Whether [context] is in one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerOwnPointerAnswer>() !=
      null;

  @override
  bool updateShouldNotify(LedgerOwnPointerAnswer oldWidget) => false;
}

class _Wash extends CustomPainter {
  const _Wash(this.color, this.corners);

  final Color color;
  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    corners.toRRect(Offset.zero & size),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Wash old) => old.color != color || old.corners != corners;
}
