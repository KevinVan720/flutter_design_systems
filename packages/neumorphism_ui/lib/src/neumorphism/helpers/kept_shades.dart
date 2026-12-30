// The soft lights and shades of many round boxes alike (a heatmap's cells), each blurred once.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Which shadow a picture shows: an inner one, by its offset and its blur, or an outer one, by its blur.
typedef NeumorphicShadeKind = (Offset? inside, double sigma);

/// Keeps shadows as pictures, so that a phone doesn't have to blur them again for each frame. Call [dispose] when you
/// no longer need it.
class NeumorphicKeptShades {
  // Two pixels to a logical one: what is drawn is soft, and the shape round it is drawn or clipped sharp.
  static const double _scale = 2;

  // More than a heatmap and its key have at once: beyond it the grid is being resized.
  static const int _most = 40;

  final Map<(int, int, int, NeumorphicShadeKind), ui.Image> _pictures = {};

  /// Draws a shadow for [box] in [color]. The first time, [draw] paints it in white, at most [reach] outside the box.
  void paint(
    Canvas canvas,
    RRect box,
    NeumorphicShadeKind kind,
    Color color, {
    required double reach,
    required void Function(Canvas canvas) draw,
  }) {
    if (box.isEmpty || color.a <= 0) return;
    final area = box.outerRect.inflate(reach);
    final width = (area.width * _scale).ceil();
    final height = (area.height * _scale).ceil();
    final key = (width, height, (box.tlRadiusX * 64).round(), kind);
    var picture = _pictures[key];
    if (picture == null) {
      if (_pictures.length >= _most) dispose();
      final recorder = ui.PictureRecorder();
      draw(
        Canvas(recorder)
          ..scale(width / area.width, height / area.height)
          ..translate(-area.left, -area.top),
      );
      final recorded = recorder.endRecording();
      picture = _pictures[key] = recorded.toImageSync(width, height);
      recorded.dispose();
    }
    canvas.drawImageRect(
      picture,
      Offset.zero & Size(width.toDouble(), height.toDouble()),
      area,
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
