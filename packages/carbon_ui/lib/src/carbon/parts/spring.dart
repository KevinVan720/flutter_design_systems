// A number that moves to its new value on a spring: a thumb sliding, a
// fill growing. At once under Reduce Motion.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Rebuilds [builder] with a value that animates to [value].
class CarbonSpringValue extends StatefulWidget {
  /// Animates to [value].
  const CarbonSpringValue({
    super.key,
    required this.value,
    required this.builder,
    this.spring = (dampingRatio: 1, stiffness: 1600),
    this.child,
  });

  /// The value to animate to.
  final double value;

  /// The spring of the animation.
  final ({double dampingRatio, double stiffness}) spring;

  /// Builds the widget from the current value.
  final Widget Function(BuildContext context, double value, Widget? child)
  builder;

  /// A widget for [builder] that doesn't change with the value.
  final Widget? child;

  @override
  State<CarbonSpringValue> createState() => _CarbonSpringValueState();
}

class _CarbonSpringValueState extends State<CarbonSpringValue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(CarbonSpringValue old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value) return;
    if (rawReduceMotionOf(context)) {
      _t.value = widget.value;
      return;
    }
    _t.springTo(
      widget.value,
      rawSpring(
        dampingRatio: widget.spring.dampingRatio,
        stiffness: widget.spring.stiffness,
      ),
    );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (context, child) => widget.builder(context, _t.value, child),
  );
}
