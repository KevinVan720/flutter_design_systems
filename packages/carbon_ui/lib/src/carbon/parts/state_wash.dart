/// The background that a small control gets for hover and press.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// A square of [color] behind [child], larger than it, for hover, press and
/// focus.
class CarbonStateLayer extends StatelessWidget {
  /// A background behind [child].
  const CarbonStateLayer({
    super.key,
    required this.color,
    required this.child,
    this.extent,
    this.size,
  });

  /// The colour; null for none.
  final Color? color;

  /// The control.
  final Widget child;

  /// The width and height; null uses [CarbonMetrics.stateLayerSize].
  final double? extent;

  /// A size in place of [extent], for a control that isn't square.
  final Size? size;

  @override
  Widget build(BuildContext context) {
    final side = extent ?? CarbonTheme.of(context).metrics.stateLayerSize;
    return CustomPaint(
      painter: _PlatePainter(color, size ?? Size.square(side)),
      child: child,
    );
  }
}

class _PlatePainter extends CustomPainter {
  const _PlatePainter(this.wash, this.plate);

  final Color? wash;
  final Size plate;

  @override
  void paint(Canvas canvas, Size size) {
    final w = wash;
    if (w == null || w.a == 0) return;
    canvas.drawRect(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: plate.width,
        height: plate.height,
      ),
      Paint()..color = w,
    );
  }

  @override
  bool shouldRepaint(_PlatePainter old) =>
      old.wash != wash || old.plate != plate;
}
