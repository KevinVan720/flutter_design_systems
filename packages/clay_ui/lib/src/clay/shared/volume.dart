/// Draws the light and the shadows of a surface for any shape, such as a piece
/// of a pie chart.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Draws a soft band in [color] inside the edge of [shape]: on the side that
/// faces the light with [start], or else on the other one. [kept] keeps its
/// picture for other shapes of the same size.
void clayPaintInset(
  Canvas canvas,
  Path shape, {
  required bool start,
  required double offset,
  required double blur,
  required Color color,
  bool mirrored = false,
  ClayKeptInsets? kept,
}) {
  if (color.a <= 0) return;
  final x = mirrored ? -offset : offset;
  final away = start ? Offset(x, offset) : Offset(-x, -offset);
  final bounds = shape.getBounds();
  void band(Canvas canvas, Color color) => canvas.drawPath(
    Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(bounds.inflate(4 * blur + offset.abs() + 4))
      ..addPath(shape, away),
    Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
  );
  canvas
    ..save()
    ..clipPath(shape);
  if (kept == null) {
    band(canvas, color);
  } else {
    kept._paint(canvas, bounds, away, blur, color, band);
  }
  canvas.restore();
}

/// Keeps the pictures of the bands that [clayPaintInset] draws, for many shapes
/// of the same size, such as the cells of a heatmap. Call [dispose] when you
/// don't need them any more.
class ClayKeptInsets {
  // Two pixels to a logical one: the bands are soft, their shape is clipped.
  static const double _scale = 2;
  static const double _bleed = 1;

  final Map<(int, int, Offset, double), ui.Image> _pictures = {};

  void _paint(
    Canvas canvas,
    Rect bounds,
    Offset away,
    double blur,
    Color color,
    void Function(Canvas canvas, Color color) band,
  ) {
    if (bounds.isEmpty) return;
    final box = bounds.inflate(_bleed);
    final width = (box.width * _scale).ceil();
    final height = (box.height * _scale).ceil();
    final key = (width, height, away, blur);
    var picture = _pictures[key];
    if (picture == null) {
      // More sizes than a heatmap has at once: it is being resized.
      if (_pictures.length >= 16) dispose();
      final recorder = ui.PictureRecorder();
      band(
        Canvas(recorder)
          ..scale(width / box.width, height / box.height)
          ..translate(-box.left, -box.top),
        const Color(0xFFFFFFFF),
      );
      final recorded = recorder.endRecording();
      picture = _pictures[key] = recorded.toImageSync(width, height);
      recorded.dispose();
    }
    canvas.drawImageRect(
      picture,
      Offset.zero & Size(width.toDouble(), height.toDouble()),
      box,
      Paint()
        ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn)
        ..filterQuality = FilterQuality.low,
    );
  }

  /// Frees the pictures.
  void dispose() {
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    _pictures.clear();
  }
}

/// The width of the bands inside a shape that is [side] thick.
double clayInnerFor(double side) => (side * 0.09).clamp(2.0, 8.0);

/// Draws the shadow below a raised [shape] in [color] that is [side] thick.
/// [lift], from 0 to 1, raises it, [depth] makes the shadow stronger, and
/// [shadows] replace it.
void clayPaintDrop(
  Canvas canvas,
  Path shape, {
  required ClayColors colors,
  required Color color,
  required double side,
  double lift = 0,
  double depth = 1,
  List<BoxShadow>? shadows,
}) {
  if (shadows != null) {
    for (final s in shadows) {
      canvas.drawPath(
        shape.shift(s.offset),
        Paint()
          ..color = s.color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.blurSigma),
      );
    }
    return;
  }
  final c = colors;
  final night = c.brightness == Brightness.dark;
  final shade = c.shadeOf(color);
  final k = ((side / 48).clamp(0.5, 1.5) * 4).roundToDouble() / 4;
  double soft(double s) => math.min(s * k, math.max(2.0, side / 6));
  final blur = soft(9) + (soft(16) - soft(9)) * 0.2 * lift;
  final opacity = night ? 0.62 : (color == c.clay ? 0.26 : 0.34);
  canvas.drawPath(
    shape.shift(Offset(0, blur / 2)),
    Paint()
      ..color = shade.withValues(
        alpha: math.min(1.0, shade.a * opacity * depth),
      )
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
  );
}

/// Draws [shape] as a raised surface in [color] that is [side] thick. Its
/// shadow isn't included; draw it first with [clayPaintDrop].
void clayPaintVolume(
  Canvas canvas,
  Path shape, {
  required ClayColors colors,
  required Color color,
  required double side,
  bool mirrored = false,
  double depth = 1,
  ClayKeptInsets? kept,
}) {
  final c = colors;
  final night = c.brightness == Brightness.dark;
  final shade = c.shadeOf(color);
  canvas.drawPath(shape, Paint()..color = color);
  final inner = clayInnerFor(side);
  clayPaintInset(
    canvas,
    shape,
    start: true,
    offset: inner,
    blur: inner * 1.1,
    color: c.light.withValues(
      alpha: math.min(1.0, c.light.a * (night ? 0.16 : 0.85) * depth),
    ),
    mirrored: mirrored,
    kept: kept,
  );
  clayPaintInset(
    canvas,
    shape,
    start: false,
    offset: inner * 1.1,
    blur: inner * 1.25,
    color: shade.withValues(
      alpha: math.min(
        1.0,
        shade.a * (night ? 0.55 : (color == c.clay ? 0.20 : 0.32)) * depth,
      ),
    ),
    mirrored: mirrored,
    kept: kept,
  );
}

/// Draws [shape] as a recessed surface that is [side] thick.
void clayPaintWell(
  Canvas canvas,
  Path shape, {
  required ClayColors colors,
  required double side,
  Color? color,
  bool mirrored = false,
  ClayKeptInsets? kept,
}) {
  final c = colors;
  final night = c.brightness == Brightness.dark;
  final shade = color == null ? c.backgroundShade : c.shadeOf(color);
  canvas.drawPath(shape, Paint()..color = color ?? c.well);
  final inner = clayInnerFor(side);
  clayPaintInset(
    canvas,
    shape,
    start: true,
    offset: inner * 0.8,
    blur: inner * 0.9,
    color: shade.withValues(alpha: shade.a * (night ? 0.75 : 0.22)),
    mirrored: mirrored,
    kept: kept,
  );
  clayPaintInset(
    canvas,
    shape,
    start: false,
    offset: inner,
    blur: inner * 1.1,
    color: c.light.withValues(alpha: c.light.a * (night ? 0.06 : 0.75)),
    mirrored: mirrored,
    kept: kept,
  );
}
