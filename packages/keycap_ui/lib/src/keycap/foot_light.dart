/// Keyboard focus on a part that stands on the plate (a key, a well, a
/// tile): the keyboard's backlight spilling from under its foot, deepest
/// along the front, with no line round it. The look's one foot light: a
/// cap, a chart's well and a picker's all paint it. Not exported.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How far the foot light shows all round the foot.
const double keycapFootSpill = 2;

/// The spill's strength beside the light along the front.
const double keycapFootSpillAlpha = 0.4;

/// How far below the foot the light along the front reaches.
const double keycapFootFront = 5.5;

/// Paints the backlight spilling from under [foot] in [color]: faint all
/// round and full along the front, where the part stands off the plate, so
/// it never closes into a line round the part.
///
/// A shaped part gives its [outline], laid out for [direction]: light that
/// reaches past the foot keeps its corners' distance, and a square one stays
/// square. What stands on the foot is painted after it.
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

/// [outline] for a box [by] larger on each side: its corners keep their distance,
/// and a square one stays square.
OutlinedBorder keycapAround(OutlinedBorder outline, double by) =>
    RawCornerBorder.maybeFrom(outline)?.outset(EdgeInsets.all(by)) ?? outline;

/// Paints the light from under a focused part of [outline]'s shape.
class KeycapFootLight extends CustomPainter {
  /// The light in [color] round [outline], laid out for [direction], the
  /// part [inset] inside the box.
  KeycapFootLight({
    required this.color,
    required this.outline,
    required this.direction,
    this.inset = EdgeInsets.zero,
  });

  /// The light's colour, deepest along the front; clear paints nothing.
  final Color color;

  /// The part's shape.
  final OutlinedBorder outline;

  /// The reading direction the outline is laid out in.
  final TextDirection direction;

  /// How far inside the box the part lies.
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
