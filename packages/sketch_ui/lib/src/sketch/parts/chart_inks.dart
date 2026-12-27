/// The colours of a chart's series, for a chart built from Sketch's parts.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../pencil.dart';
import '../theme.dart';

/// The colour of series [index]: the accent, then the theme's tones, each as
/// the palette gives it.
Color sketchSeriesColor(SketchColors c, int index) {
  final tones = [c.accent, c.info, c.success, c.danger, c.warning, c.textMuted];
  return tones[index % tones.length];
}

/// Each series' hatch angle, so that series differ without colour.
const sketchSeriesAngles = [
  math.pi / 4,
  -math.pi / 4,
  0.0,
  math.pi / 2,
  math.pi / 8,
  -3 * math.pi / 8,
];

/// Hatching across [rect] at [angle], [gap] apart.
void sketchSeriesHatch(
  Canvas canvas,
  Rect rect,
  double angle,
  Paint pen, {
  double gap = 5,
}) {
  final c = rect.center;
  final reach = rect.longestSide;
  canvas
    ..save()
    ..clipRect(rect)
    ..translate(c.dx, c.dy)
    ..rotate(angle);
  for (var x = -reach; x <= reach; x += gap) {
    canvas.drawLine(Offset(x, -reach), Offset(x, reach), pen);
  }
  canvas.restore();
}

/// A series in a legend: a small box hatched as the series is.
class SketchSeriesSwatch extends CustomPainter {
  /// A box in [color], hatched at [angle].
  const SketchSeriesSwatch(this.color, this.angle, this.roughness);

  /// The series' colour.
  final Color color;

  /// Its strokes' angle.
  final double angle;

  /// How much the hand wanders.
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    sketchSeriesHatch(
      canvas,
      rect,
      angle,
      Paint()
        ..color = color
        ..strokeWidth = 1.2,
      gap: 3,
    );
    canvas.drawPath(
      SketchPencil.box(
        0x7377 ^ color.toARGB32(),
        rect.deflate(0.5),
        wobble: 0.5 * roughness,
        overshoot: 0,
      ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(SketchSeriesSwatch old) =>
      old.color != color || old.angle != angle || old.roughness != roughness;
}
