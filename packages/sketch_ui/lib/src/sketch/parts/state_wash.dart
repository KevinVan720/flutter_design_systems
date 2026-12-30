/// The background of a small control while it is hovered or pressed.
library;

import 'package:flutter/widgets.dart';

import '../pencil.dart';
import '../theme.dart';

/// A circle of [color] behind [child], larger than it, for hover and press.
class SketchStateLayer extends StatelessWidget {
  /// A circle behind [child].
  const SketchStateLayer({
    super.key,
    this.color,
    required this.child,
    this.diameter,
  });

  /// The colour; null draws nothing.
  final Color? color;

  /// The control.
  final Widget child;

  /// The width of the circle; null uses [SketchMetrics.stateLayerSize].
  final double? diameter;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return CustomPaint(
      painter: _WashPainter(
        color,
        diameter ?? theme.metrics.stateLayerSize,
        theme.effects.line,
      ),
      child: child,
    );
  }
}

class _WashPainter extends CustomPainter {
  const _WashPainter(this.wash, this.diameter, this.roughness);

  final Color? wash;
  final double diameter;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final w = wash;
    if (w == null || w.a == 0) return;
    // Laid by hand, a little off round.
    canvas.drawPath(
      SketchPencil.disc(
        0x7761,
        Rect.fromCircle(center: size.center(Offset.zero), radius: diameter / 2),
        wobble: 1.2 * roughness,
      ),
      Paint()..color = w,
    );
  }

  @override
  bool shouldRepaint(_WashPainter old) =>
      old.wash != wash ||
      old.diameter != diameter ||
      old.roughness != roughness;
}
