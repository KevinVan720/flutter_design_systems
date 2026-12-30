import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'press_timing.dart';

/// The opacity while it is pressed.
const double _pressedOpacity = 0.7;

/// The area in which a press on a checkbox or a switch shows, as large as its
/// tap target. Its [FrostedPressedSurface] becomes paler. For Frosted's own
/// components.
class FrostedPressArea extends StatefulWidget {
  /// Shows a press on [child].
  const FrostedPressArea({
    required this.enabled,
    required this.child,
    super.key,
  });

  /// Whether a press shows.
  final bool enabled;

  /// The control.
  final Widget child;

  /// Whether the [FrostedPressArea] round [context] is pressed.
  static bool isDown(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_PressScope>()
          ?.notifier
          ?.value ??
      false;

  @override
  State<FrostedPressArea> createState() => _FrostedPressAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('enabled', enabled));
  }
}

class _FrostedPressAreaState extends State<FrostedPressArea> {
  final ValueNotifier<bool> _down = ValueNotifier<bool>(false);

  @override
  void didUpdateWidget(FrostedPressArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _down.value = false;
  }

  @override
  void dispose() {
    _down.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) {
      if (widget.enabled) _down.value = true;
    },
    onPointerUp: (_) => _down.value = false,
    onPointerCancel: (_) => _down.value = false,
    child: _PressScope(notifier: _down, child: widget.child),
  );
}

class _PressScope extends InheritedNotifier<ValueNotifier<bool>> {
  const _PressScope({required super.notifier, required super.child});
}

/// The part of a checkbox or a switch that becomes paler while its
/// [FrostedPressArea] is pressed.
class FrostedPressedSurface extends StatelessWidget {
  /// Makes [child] paler while it is pressed.
  const FrostedPressedSurface({required this.child, super.key});

  /// The surface.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_PressScope>();
    final down = scope?.notifier?.value ?? false;
    final motion = FrostedMotion.of(context);
    return AnimatedOpacity(
      opacity: down ? _pressedOpacity : 1,
      duration: frostedPressTiming(motion, pressed: down),
      curve: motion.curve,
      child: child,
    );
  }
}
