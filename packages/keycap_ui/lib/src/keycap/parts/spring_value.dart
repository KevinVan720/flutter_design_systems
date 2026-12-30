/// A number and a colour that move to each new value.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds [builder] with a number that moves to [value]. With Reduce Motion it
/// is there at once.
class KeycapSpringValue extends StatefulWidget {
  /// A number that moves to [value].
  const KeycapSpringValue({
    super.key,
    required this.value,
    required this.spring,
    required this.builder,
    this.spatial = true,
    this.child,
  });

  /// The value it moves to.
  final double value;

  /// How it moves.
  final RawMotion spring;

  /// Whether it moves something, which doesn't bounce with Reduce Motion, or
  /// only changes a colour.
  final bool spatial;

  /// Builds the widget for the current number.
  final Widget Function(BuildContext context, double value, Widget? child)
  builder;

  /// A widget that [builder] gets; it isn't built again as the number moves.
  final Widget? child;

  @override
  State<KeycapSpringValue> createState() => _KeycapSpringValueState();
}

class _KeycapSpringValueState extends State<KeycapSpringValue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(KeycapSpringValue old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    widget.spring.drive(
      _t,
      widget.value,
      mode: RawMotionScope.of(context),
      effects: !widget.spatial,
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

/// Builds [builder] with a colour that changes to [color] slowly.
class KeycapSpringColor extends StatefulWidget {
  /// A colour that changes to [color].
  const KeycapSpringColor({
    super.key,
    required this.color,
    required this.darken,
    required this.lighten,
    required this.builder,
    this.child,
  });

  /// The colour it changes to.
  final Color color;

  /// How it changes to a more opaque colour.
  final RawMotion darken;

  /// How it changes to a more transparent colour.
  final RawMotion lighten;

  /// Builds the widget for the current colour.
  final Widget Function(BuildContext context, Color color, Widget? child)
  builder;

  /// A widget that [builder] gets; it isn't built again as the colour changes.
  final Widget? child;

  @override
  State<KeycapSpringColor> createState() => _KeycapSpringColorState();
}

class _KeycapSpringColorState extends State<KeycapSpringColor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late Color _from = widget.color;
  late Color _to = widget.color;

  Color get _now =>
      _t.value >= 1 ? _to : Color.lerp(_from, _to, _t.value.clamp(0.0, 1.0))!;

  @override
  void didUpdateWidget(KeycapSpringColor old) {
    super.didUpdateWidget(old);
    if (widget.color == _to) return;
    final now = _now;
    final s = widget.color.a > now.a ? widget.darken : widget.lighten;
    _from = now;
    _to = widget.color;
    _t.value = 0;
    s.drive(_t, 1, mode: RawMotionScope.of(context), effects: true);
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
