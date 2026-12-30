/// Reads what a painter draws from its pixels, whichever calls it draws with.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The outline that [paint] leaves free round the middle of [area]: the edge of the
/// part that a shadow, a glow or a focus ring goes round, to a quarter of a pixel.
///
/// It is read from the picture, so it is the same whether the light is a blurred
/// shape in a clip, a gradient or a net of points. Where nothing is drawn on a side
/// the outline goes on as far as [area], which should reach past what is drawn. Null
/// where something lies on the middle of [area], or nothing is drawn round it.
///
/// ```dart
/// final part = Offset.zero & const Size(120, 44);
/// final edge = await readDrawnHole(
///   tester,
///   (canvas) => paintSoftShadow(
///     canvas,
///     RRect.fromRectAndRadius(part, const Radius.circular(12)),
///     color: const Color(0x66000000),
///     sigma: 4,
///     outside: true,
///   ),
///   area: part.inflate(20),
/// );
/// expect(edge!.getBounds().width, closeTo(120, .5));
/// expect(edge.contains(const Offset(1, 1)), isFalse, reason: 'it is round');
/// ```
Future<Path?> readDrawnHole(
  WidgetTester tester,
  void Function(Canvas canvas) paint, {
  required Rect area,
}) async {
  const scale = 4;
  final width = (area.width * scale).ceil();
  final height = (area.height * scale).ceil();
  if (width <= 0 || height <= 0) return null;
  final recorder = ui.PictureRecorder();
  paint(
    Canvas(recorder)
      ..scale(scale.toDouble())
      ..translate(-area.left, -area.top),
  );
  final picture = recorder.endRecording();
  final data = await tester.runAsync(() async {
    final image = picture.toImageSync(width, height);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes;
  });
  picture.dispose();
  return _hole(data!, width, height, area.topLeft, scale);
}

Path? _hole(ByteData pixels, int width, int height, Offset origin, int scale) {
  // How far from the start of its soft edge a shadow is at its strongest.
  final edge = 3 * scale ~/ 2;
  // How many steps free from pixel [from] on, [step] bytes on at a time, of [most].
  int free(int from, int step, int most) {
    int strength(int i) => pixels.getUint8((from + i * step) * 4 + 3);
    var i = 0;
    while (i < most && strength(i) <= 2) {
      i++;
    }
    if (i == most) return most;
    // The edge is where it has come half the way.
    var full = 0;
    for (var k = i; k < math.min(i + edge, most); k++) {
      full = math.max(full, strength(k));
    }
    while (strength(i) * 2 < full) {
      i++;
    }
    return i;
  }

  final middle = width ~/ 2, center = height ~/ 2;
  final down = free(center * width + middle, width, height - center);
  final up = free(center * width + middle, -width, center + 1);
  if (down == 0 || up == 0) return null;
  final left = <Offset>[], right = <Offset>[];
  var found = down < height - center || up < center + 1;
  for (var y = center - up + 1; y < center + down; y++) {
    final from = y * width + middle;
    final before = free(from, -1, middle + 1),
        after = free(from, 1, width - middle);
    found = found || before < middle + 1 || after < width - middle;
    for (final line in [y, y + 1]) {
      left.add(Offset(middle - before + 1.0, line.toDouble()));
      right.add(Offset((middle + after).toDouble(), line.toDouble()));
    }
  }
  if (!found) return null;
  return Path()..addPolygon([
    for (final at in left.followedBy(right.reversed))
      origin + at / scale.toDouble(),
  ], true);
}
