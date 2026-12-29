// The arrow a tooltip's and a popover's bubble wears, painted on its edge.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../components/tooltip/arrow_placement.dart';

/// Paints a bubble's arrow: a [height] triangle in [fill] on the edge
/// [placement] says (inside the [height] of space left at the top and the
/// foot of [size]), its centre at the placement's offset kept clear of the
/// corners. With an [edge], the bubble's own line goes round it. Plumbing of the
/// tooltip and the popover.
void fluent2PaintArrow(
  Canvas canvas,
  Size size, {
  required Fluent2ArrowPlacement placement,
  required Color fill,
  required double height,
  required double corner,
  Color? edge,
}) {
  final half = height;
  final x = placement.offset
      .clamp(
        corner * 2 + half,
        math.max(corner * 2 + half, size.width - corner * 2 - half),
      )
      .toDouble();
  final (foot, tip) = placement.isAbove
      ? (size.height - height - 1, size.height)
      : (height + 1, 0.0);
  final path = Path()
    ..moveTo(x - half, foot)
    ..lineTo(x, tip)
    ..lineTo(x + half, foot);
  canvas.drawPath(path, Paint()..color = fill);
  if (edge != null) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..color = edge,
    );
  }
}
