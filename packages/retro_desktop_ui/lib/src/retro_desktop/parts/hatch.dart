import 'package:flutter/widgets.dart';

/// Fills [bar] for the [index]th series of a chart or part of a meter: [ink],
/// with lines of [paper] through it, so that five neighbours are told apart
/// without their colours. The first is solid.
void retroDesktopPaintBar(
  Canvas canvas,
  Rect bar,
  Color ink,
  Color paper,
  int index,
) {
  canvas.drawRect(bar, Paint()..color = ink);
  canvas.save();
  canvas.clipRect(bar);
  final stroke = Paint()
    ..color = paper
    ..strokeWidth = 1;
  switch (index % 5) {
    case 0:
      // Solid is the first series; its legend carries the same solid swatch.
      break;
    case 1:
      for (double x = -bar.height; x < bar.width; x += 6) {
        canvas.drawLine(
          Offset(bar.left + x, bar.bottom),
          Offset(bar.left + x + bar.height, bar.top),
          stroke,
        );
      }
    case 2:
      for (double x = 0; x < bar.width + bar.height; x += 6) {
        canvas.drawLine(
          Offset(bar.left + x, bar.bottom),
          Offset(bar.left + x - bar.height, bar.top),
          stroke,
        );
      }
    case 3:
      for (double x = bar.left + 3; x < bar.right; x += 6) {
        canvas.drawLine(Offset(x, bar.top), Offset(x, bar.bottom), stroke);
      }
    case 4:
      for (double y = bar.top + 3; y < bar.bottom; y += 6) {
        canvas.drawLine(Offset(bar.left, y), Offset(bar.right, y), stroke);
      }
  }
  canvas.restore();
}
