// The soft lights and shades of many round boxes alike (a heatmap's cells), each blurred once.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Which light or shade a picture holds: the sunken ones by where they are moved and how soft they are, a cast one
/// (nowhere) by its softness alone.
typedef NeumorphicShadeKind = (Offset? inside, double sigma);

/// Keeps each light and shade as a white picture and draws it in its colour: a phone's renderer blurs one in passes of
/// its own, and does it anew for every frame it is in. Whoever makes it calls [dispose].
class NeumorphicKeptShades {
  // Two pixels to a logical one: what is drawn is soft, and the shape round it is drawn or clipped sharp.
  static const double _scale = 2;

  // More than a heatmap and its key have at once: beyond it the grid is being resized.
  static const int _most = 40;

  final Map<(int, int, int, NeumorphicShadeKind), ui.Image> _pictures = {};

  /// Draws, in [color], what [draw] paints in white for [box] and [kind]: all of it lies within [reach] of the box.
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

  /// Lets the pictures go; the next paint makes them anew.
  void dispose() {
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    _pictures.clear();
  }
}
