/// How the series of a chart are filled, each in its own way.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../hatch.dart';
import '../pencil.dart';
import 'chart_inks.dart';

/// Fills [rect] as series [series] in [pattern], with lines in [pen] about
/// [gap] apart. Clip the canvas to the shape first.
///
/// The series differ without colour, by the angle, the distance or the opacity
/// of what fills them. [over] adds a second pattern, for the selected one.
void sketchSeriesFill(
  Canvas canvas,
  Rect rect,
  int series,
  Paint pen, {
  required SketchHatchPattern pattern,
  double gap = 5,
  bool over = false,
}) {
  if (rect.isEmpty) return;
  final i = series % sketchSeriesAngles.length;
  final angle = sketchSeriesAngles[i] + (over ? math.pi / 2 : 0);
  switch (pattern) {
    case SketchHatchPattern.hachure:
      sketchSeriesHatch(canvas, rect, angle, pen, gap: gap);
    case SketchHatchPattern.crossHatch:
      final (turn, spread) = _crossed[i];
      for (final way in [0.0, math.pi / 2]) {
        sketchSeriesHatch(
          canvas,
          rect,
          turn + way + (over ? math.pi / 4 : 0),
          pen,
          gap: gap * spread,
        );
      }
    case SketchHatchPattern.dashed:
      _turned(canvas, rect, angle, (reach) {
        var row = 0;
        for (var x = -reach; x <= reach; x += gap, row++) {
          final step = gap * 2.1;
          for (var y = -reach - row % 2 * step / 2; y <= reach; y += step) {
            canvas.drawLine(Offset(x, y), Offset(x, y + gap * 1.2), pen);
          }
        }
      });
    case SketchHatchPattern.zigzag:
      final line = Path();
      final tooth = gap * 0.8;
      // An eighth on, so that the first two run level and upright: on a slope a
      // zigzag reads as stairs.
      _turned(canvas, rect, angle + math.pi / 4, (reach) {
        for (var x = -reach; x <= reach; x += gap * 1.6) {
          line.moveTo(x, -reach);
          var out = true;
          for (var y = -reach + gap; y <= reach + gap; y += gap) {
            line.lineTo(out ? x + tooth : x, y);
            out = !out;
          }
        }
        canvas.drawPath(
          line,
          Paint()
            ..color = pen.color
            ..strokeWidth = pen.strokeWidth
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round,
        );
      });
    case SketchHatchPattern.dots:
      final (spread, size) = _dotted[i];
      final step = gap * spread;
      // A dot as heavy as the stroke it stands for.
      final radius = math.sqrt(pen.strokeWidth * gap / math.pi) * size;
      final ink = Paint()..color = pen.color;
      // More dots between the dots would run into stripes: a tint behind them.
      if (over) {
        canvas.drawRect(
          rect,
          Paint()..color = pen.color.withValues(alpha: pen.color.a * 0.3),
        );
        return;
      }
      _turned(canvas, rect, 0, (reach) {
        var row = 0;
        for (var y = -reach; y <= reach; y += step, row++) {
          final from = -reach + (row.isOdd ? step / 2 : 0);
          for (var x = from; x <= reach; x += step) {
            canvas.drawCircle(Offset(x, y), radius, ink);
          }
        }
      });
    case SketchHatchPattern.solid:
      // Strokes let the paper through and are drawn stronger for it; a tint is
      // as deep in the plot as in the legend.
      final lay = math.min(1.0, pen.color.a / 0.6);
      canvas.drawRect(
        rect,
        Paint()..color = pen.color.withValues(alpha: lay * _depths[i]),
      );
  }
}

/// The angle and the distance of the crossed lines of each series.
const _crossed = [
  (math.pi / 4, 1.3),
  (0.0, 1.3),
  (math.pi / 4, 2.3),
  (0.0, 2.3),
  (math.pi / 8, 1.8),
  (-math.pi / 8, 2.3),
];

/// The distance and the size of the dots of each series.
const _dotted = [
  (1.0, 1.0),
  (1.8, 1.7),
  (1.0, 0.55),
  (1.8, 0.8),
  (1.35, 1.3),
  (2.4, 2.2),
];

/// The opacity of the plain colour of each series.
const _depths = [0.62, 0.29, 0.95, 0.12, 0.45, 0.78];

/// Calls [draw] with the canvas turned by [angle] round the middle of [rect]
/// and clipped to it. [draw] gets the distance to cover on each side.
void _turned(
  Canvas canvas,
  Rect rect,
  double angle,
  void Function(double reach) draw,
) {
  canvas
    ..save()
    ..clipRect(rect)
    ..translate(rect.center.dx, rect.center.dy)
    ..rotate(angle);
  draw(rect.longestSide);
  canvas.restore();
}

/// A small box for a legend, filled as its series.
class SketchSeriesMark extends CustomPainter {
  /// A box for series [series] in [color].
  const SketchSeriesMark(this.color, this.series, this.pattern, this.roughness);

  /// The colour of the series.
  final Color color;

  /// The index of the series.
  final int series;

  /// The pattern, from the theme's [SketchEffects.hatch].
  final SketchHatchPattern pattern;

  /// How much the outline wobbles.
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    sketchSeriesFill(canvas, rect, series, pen, pattern: pattern, gap: 3);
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
  bool shouldRepaint(SketchSeriesMark old) =>
      old.color != color ||
      old.series != series ||
      old.pattern != pattern ||
      old.roughness != roughness;
}
