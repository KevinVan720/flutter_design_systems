/// Whether a custom paint draws anything. For ui_core_test's own checks; not exported.
library;

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

/// Whether the painters of [paint] draw nothing that can be seen, without its child.
///
/// In a widget test, give the tester's `runAsync` as [runAsync].
Future<bool> drawsNothing(
  RenderCustomPaint paint,
  Future<T?> Function<T>(Future<T> Function() work)? runAsync,
) async {
  final size = paint.size;
  if (size.isEmpty) return true;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  paint.painter?.paint(canvas, size);
  paint.foregroundPainter?.paint(canvas, size);
  final picture = recorder.endRecording();
  Future<bool> read() async {
    final image = await picture.toImage(size.width.ceil(), size.height.ceil());
    try {
      final data = (await image.toByteData())!;
      for (var at = 3; at < data.lengthInBytes; at += 4) {
        if (data.getUint8(at) > 0) return false;
      }
      return true;
    } finally {
      image.dispose();
    }
  }

  try {
    return (runAsync == null ? await read() : await runAsync(read)) ?? false;
  } finally {
    picture.dispose();
  }
}
