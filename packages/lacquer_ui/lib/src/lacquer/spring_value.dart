/// Numbers and colours that move to a new value with a spring.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Moves a number to a new [value] with a spring.
class LacquerSpringValue extends StatefulWidget {
  /// Follows [value].
  const LacquerSpringValue({
    super.key,
    required this.value,
    required this.spring,
    required this.builder,
    this.spatial = true,
    this.child,
  });

  /// The number to reach.
  final double value;

  /// The spring.
  final ({double dampingRatio, double stiffness}) spring;

  /// Whether it moves something, which doesn't bounce with Reduce Motion, or
  /// only changes a colour.
  final bool spatial;

  /// Builds the widget for the current number.
  final Widget Function(BuildContext context, double value, Widget? child)
  builder;

  /// Given to [builder] as it is.
  final Widget? child;

  @override
  State<LacquerSpringValue> createState() => _LacquerSpringValueState();
}

class _LacquerSpringValueState extends State<LacquerSpringValue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(LacquerSpringValue old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    final policy = RawMotionPolicy.of(context);
    final s = widget.spring;
    _t.springTo(
      widget.value,
      widget.spatial
          ? policy.spatial(dampingRatio: s.dampingRatio, stiffness: s.stiffness)
          : policy.effects(
              dampingRatio: s.dampingRatio,
              stiffness: s.stiffness,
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

/// Moves a colour to a new [color] with a spring: [darken] when the new one is
/// less transparent, [lighten] otherwise.
class LacquerSpringColor extends StatefulWidget {
  /// Follows [color].
  const LacquerSpringColor({
    super.key,
    required this.color,
    required this.darken,
    required this.lighten,
    required this.builder,
    this.child,
  });

  /// The colour to reach.
  final Color color;

  /// The spring toward a less transparent colour.
  final ({double dampingRatio, double stiffness}) darken;

  /// The spring toward a more transparent colour.
  final ({double dampingRatio, double stiffness}) lighten;

  /// Builds the widget for the current colour.
  final Widget Function(BuildContext context, Color color, Widget? child)
  builder;

  /// Given to [builder] as it is.
  final Widget? child;

  @override
  State<LacquerSpringColor> createState() => _LacquerSpringColorState();
}

class _LacquerSpringColorState extends State<LacquerSpringColor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late Color _from = widget.color;
  late Color _to = widget.color;

  Color get _now =>
      _t.value >= 1 ? _to : Color.lerp(_from, _to, _t.value.clamp(0.0, 1.0))!;

  @override
  void didUpdateWidget(LacquerSpringColor old) {
    super.didUpdateWidget(old);
    if (widget.color == _to) return;
    final now = _now;
    final s = widget.color.a > now.a ? widget.darken : widget.lighten;
    _from = now;
    _to = widget.color;
    _t
      ..value = 0
      ..springTo(
        1,
        RawMotionPolicy.of(context)
            .effects(dampingRatio: s.dampingRatio, stiffness: s.stiffness),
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
    builder: (context, child) => widget.builder(context, _now, child),
  );
}
