import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Moves a number to a new [value] with the theme's motion.
class CivicSpringValue extends StatefulWidget {
  /// Follows [value].
  const CivicSpringValue({
    super.key,
    required this.value,
    required this.builder,
    this.role = CivicMotionRole.state,
    this.motion,
    this.effects = false,
    this.child,
  });

  /// The number to reach.
  final double value;

  /// Which motion of the theme it uses.
  final CivicMotionRole role;

  /// The motion to use instead of the theme's.
  final RawMotion? motion;

  /// Whether it is for a colour or an opacity, which still fades with reduced
  /// motion.
  final bool effects;

  /// Builds the content with the current number.
  final ValueWidgetBuilder<double> builder;

  /// Given to [builder] as it is.
  final Widget? child;

  @override
  State<CivicSpringValue> createState() => _CivicSpringValueState();
}

class _CivicSpringValueState extends State<CivicSpringValue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(CivicSpringValue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      final motion = widget.motion ?? context.civicTheme.motion.of(widget.role);
      motion.drive(
        _controller,
        widget.value,
        mode: RawMotionScope.of(context),
        effects: widget.effects,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) =>
        widget.builder(context, _controller.value, child),
    child: widget.child,
  );
}
