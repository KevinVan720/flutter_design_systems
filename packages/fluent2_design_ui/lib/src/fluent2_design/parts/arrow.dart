// The arrow a tooltip's and a popover's bubble wears, painted on its edge.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../components/tooltip/arrow_placement.dart';

/// Paints a bubble's arrow: a [height] triangle in [fill] on the edge
/// [placement] says (inside the [height] of space left at the top and the
/// foot of [size]), its centre at the placement's offset kept clear of the
/// corners, its two free sides in [line] where the bubble has one. Plumbing of
/// the tooltip and the popover.
void fluent2PaintArrow(
  Canvas canvas,
  Size size, {
  required Fluent2ArrowPlacement placement,
  required Color fill,
  required double height,
  required double corner,
  Color? line,
}) {
  final half = height;
  final x = placement.offset
      .clamp(
        corner * 2 + half,
        math.max(corner * 2 + half, size.width - corner * 2 - half),
      )
      .toDouble();
  final path = Path();
  if (placement.isAbove) {
    final y = size.height - height;
    path
      ..moveTo(x - half, y - 1)
      ..lineTo(x + half, y - 1)
      ..lineTo(x, size.height)
      ..close();
  } else {
    path
      ..moveTo(x - half, height + 1)
      ..lineTo(x + half, height + 1)
      ..lineTo(x, 0)
      ..close();
  }
  canvas.drawPath(path, Paint()..color = fill);
  if (line == null || line.a == 0) return;
  // From the middle of the bubble's own line, inside the arrow's sides.
  final (edge, tip) = placement.isAbove
      ? (size.height - height - .5, size.height - .7)
      : (height + .5, .7);
  canvas.drawPath(
    Path()
      ..moveTo(x - half + .5, edge)
      ..lineTo(x, tip)
      ..lineTo(x + half - .5, edge),
    Paint()
      ..color = line
      ..style = PaintingStyle.stroke,
  );
}
