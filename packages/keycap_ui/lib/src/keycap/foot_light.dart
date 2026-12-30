/// The light round a component with the keyboard focus. Not exported.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How far the light reaches on every side.
const double keycapFootSpill = 2;

/// How strong the light on every side is, as a share of that below the
/// component.
const double keycapFootSpillAlpha = 0.4;

/// How far the light reaches below the component.
const double keycapFootFront = 5.5;

/// Draws the light round a component that fills [foot], in [color]. A component
/// with a shape of its own gives its [outline], and the [direction] for that.
void paintKeycapFootLight(
  Canvas canvas,
  RRect foot,
  Color color, {
  OutlinedBorder? outline,
  TextDirection? direction,
}) {
  if (color.a == 0) return;
  void put(RRect at, double by, Color color, double sigma) => paintSoftShadow(
    canvas,
    RawCornerBorder.outsetRRect(at, by),
    color: color,
    sigma: sigma,
    shape: outline == null ? null : keycapAround(outline, by),
    textDirection: direction,
  );

  put(
    foot,
    keycapFootSpill,
    color.withValues(alpha: color.a * keycapFootSpillAlpha),
    3,
  );
  put(foot.shift(const Offset(0, keycapFootFront)), 1.5, color, 1.8);
}

/// The [outline] for a box that is larger by [by] on each side.
OutlinedBorder keycapAround(OutlinedBorder outline, double by) =>
    RawCornerBorder.maybeFrom(outline)?.outset(EdgeInsets.all(by)) ?? outline;

/// Draws the light round a component with the shape [outline].
class KeycapFootLight extends CustomPainter {
  /// The light in [color] round [outline], for a component that is [inset]
  /// inside the box.
  KeycapFootLight({
    required this.color,
    required this.outline,
    required this.direction,
    this.inset = EdgeInsets.zero,
  });

  /// The colour of the light; transparent draws nothing.
  final Color color;

  /// The shape of the component.
  final OutlinedBorder outline;

  /// The text direction, for corners that differ.
  final TextDirection direction;

  /// How far the component is inside the box.
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0 || size.isEmpty) return;
    final foot = inset.deflateRect(Offset.zero & size);
    paintKeycapFootLight(
      canvas,
      RRect.fromRectXY(foot, 0, 0),
      color,
      outline: outline,
      direction: direction,
    );
  }

  @override
  bool shouldRepaint(KeycapFootLight old) =>
      old.color != color ||
      old.outline != outline ||
      old.direction != direction ||
      old.inset != inset;
}
