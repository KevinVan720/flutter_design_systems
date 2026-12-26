import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'face.dart';
import 'outline.dart';

/// The shadow of a piece with [outline]: as deep as [lift] says, [strength]
/// times as strong. A piece that is [edged] has no dark line at its foot. Not
/// exported.
void onePaintShadow(
  Canvas canvas,
  OneOutline outline,
  OneLift lift, {
  required double strength,
  required bool isDark,
  bool edged = false,
}) {
  final high = lift == OneLift.high;
  final slight = lift == OneLift.slight;
  final box = outline.rect;
  Color black(double share) =>
      Color.fromRGBO(0, 0, 0, math.min(share * strength, 1));
  OneOutline moved(double y) =>
      OneOutline(box.translate(0, y), outline.radius, corners: outline.corners);
  // Only round the piece: some of them let the page through.
  canvas
    ..save()
    ..clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(box.inflate(90))
        ..addPath(outline.toPath(), Offset.zero),
    );
  final (a, down, soft) = slight
      ? (isDark ? 0.3 : 0.055, 1.5, 2.5)
      : high
      ? (isDark ? 0.4 : 0.14, 8.0, 14.0)
      : isDark
      ? (0.4, 6.0, 9.0)
      : (0.09, 5.0, 8.0);
  moved(down).draw(
    canvas,
    Paint()
      ..color = black(a)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, soft),
  );
  if (!isDark && !edged) {
    moved(slight ? 0.4 : 0).draw(
      canvas,
      Paint()
        ..color = black(high ? 0.3 : (slight ? 0.09 : 0.16))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5),
    );
  }
  canvas.restore();
}
