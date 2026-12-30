library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import '../theme.dart';

/// The light of the keyboard focus round [child].
class StudioFocusLight extends StatefulWidget {
  /// The light in the colour [edge] round [child].
  const StudioFocusLight({
    super.key,
    required this.edge,
    required this.radius,
    required this.child,
    this.sink = 0,
  });

  /// The colour of the light; transparent for none.
  final Color edge;

  /// The radius of the corners.
  final double radius;

  /// How far the button is pressed down.
  final double sink;

  /// The surface.
  final Widget child;

  @override
  State<StudioFocusLight> createState() => _StudioFocusLightState();
}

class _StudioFocusLightState extends State<StudioFocusLight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: 1,
  );
  late Color _from = widget.edge;
  late Color _to = widget.edge;

  Color get _now => Color.lerp(_from, _to, _t.value.clamp(0.0, 1.0))!;

  @override
  void didUpdateWidget(StudioFocusLight old) {
    super.didUpdateWidget(old);
    if (widget.edge == _to) return;
    _from = _now;
    _to = widget.edge;
    _t.value = 0;
    _t.springTo(
      1,
      RawMotionPolicy.of(context).effects(
        dampingRatio: StudioTheme.of(context).motion.lamp.dampingRatio,
        stiffness: StudioTheme.of(context).motion.lamp.stiffness,
      ),
    );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final light = StudioLight.of(context);
    return AnimatedBuilder(
      animation: _t,
      builder: (context, child) => CustomPaint(
        painter: _Edge(
          color: _now,
          light: light,
          radius: widget.radius,
          sink: widget.sink,
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _Edge extends CustomPainter {
  const _Edge({
    required this.color,
    required this.light,
    required this.radius,
    required this.sink,
  });

  final Color color;
  final StudioLight light;
  final double radius;
  final double sink;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = RRect.fromRectAndRadius(
      (Offset.zero & size).shift(Offset(0, sink)),
      Radius.circular(radius),
    );
    paintStudioFocusLight(canvas, outline, color, light);
  }

  @override
  bool shouldRepaint(_Edge old) =>
      old.color != color ||
      old.light.colors != light.colors ||
      old.radius != radius ||
      old.sink != sink;
}
