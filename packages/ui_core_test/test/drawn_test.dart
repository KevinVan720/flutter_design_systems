// The edge of what a light goes round is read from the picture, however it is drawn.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/drawn.dart';

void main() {
  const part = Rect.fromLTWH(3, 5, 120, 44);
  final box = RRect.fromRectAndRadius(part, const Radius.circular(12));
  const color = Color(0xCC2030A0);

  for (final (name, paint) in <(String, void Function(Canvas))>[
    (
      'a net of points',
      (canvas) => paintSoftShadow(
        canvas,
        box,
        color: color,
        sigma: 4,
        offset: const Offset(1, 1),
        outside: true,
      ),
    ),
    (
      'a blurred shape in a clip',
      (canvas) => canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(part.inflate(30))
            ..addRRect(box),
        )
        ..drawRRect(
          box.shift(const Offset(1, 1)),
          Paint()
            ..color = color
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        )
        ..restore(),
    ),
    (
      'a line',
      (canvas) =>
          canvas.drawDRRect(box.inflate(2), box, Paint()..color = color),
    ),
  ]) {
    testWidgets('round a part, drawn as $name', (tester) async {
      final edge = (await readDrawnHole(
        tester,
        paint,
        area: part.inflate(20),
      ))!;
      final bounds = edge.getBounds();
      for (final (got, want) in [
        (bounds.left, part.left),
        (bounds.top, part.top),
        (bounds.right, part.right),
        (bounds.bottom, part.bottom),
      ]) {
        expect(got, closeTo(want, .5));
      }
      // The corner is as round as the part's: 12 (√2 - 1) in on its diagonal.
      const into = 12 * .2929;
      expect(
        edge.contains(part.topLeft + const Offset(into + .5, into + .5)),
        isTrue,
      );
      expect(
        edge.contains(part.topLeft + const Offset(into - .5, into - .5)),
        isFalse,
      );
      expect(
        edge.contains(part.bottomRight - const Offset(into + .5, into + .5)),
        isTrue,
      );
      expect(
        edge.contains(part.bottomRight - const Offset(into - .5, into - .5)),
        isFalse,
      );
    });
  }

  testWidgets('nothing round it, or something on it, is no edge', (
    tester,
  ) async {
    final area = part.inflate(20);
    expect(await readDrawnHole(tester, (canvas) {}, area: area), isNull);
    expect(
      await readDrawnHole(
        tester,
        (canvas) => canvas.drawRRect(box, Paint()..color = color),
        area: area,
      ),
      isNull,
    );
  });
}
