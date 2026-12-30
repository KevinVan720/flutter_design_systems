/// A value that follows another one on a spring.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Calls [builder] with a value that moves to [target] on a spring.
class ClaySpring extends StatefulWidget {
  /// A value that moves to [target].
  const ClaySpring({
    super.key,
    required this.target,
    required this.builder,
    this.damping,
    this.stiffness,
  });

  /// The value it moves to.
  final double target;

  /// Builds the content for the current value.
  final Widget Function(BuildContext context, double value) builder;

  /// The damping ratio of the spring; null uses [ClayMotion.slide] of the
  /// theme.
  final double? damping;

  /// The stiffness of the spring; null uses [ClayMotion.slide] of the theme.
  final double? stiffness;

  @override
  State<ClaySpring> createState() => _ClaySpringState();
}

class _ClaySpringState extends State<ClaySpring>
    with SingleTickerProviderStateMixin {
  late final AnimationController _value = AnimationController.unbounded(
    vsync: this,
    value: widget.target,
  );

  @override
  void didUpdateWidget(ClaySpring old) {
    super.didUpdateWidget(old);
    if (old.target != widget.target) {
      final slide = ClayTheme.of(context).motion.slideSpring;
      _value.springTo(
        widget.target,
        RawMotionPolicy.of(context).spatial(
          dampingRatio: widget.damping ?? slide.dampingRatio,
          stiffness: widget.stiffness ?? slide.stiffness,
        ),
      );
    }
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _value,
    builder: (context, _) => widget.builder(context, _value.value),
  );
}
