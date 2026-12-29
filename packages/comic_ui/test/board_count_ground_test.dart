// A column's count stands on a clear ground while a card is over the column,
// which is printed in dots then.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the count, ${brightness.name}', (tester) async {
      final shot = GlobalKey();
      await tester.pumpWidget(
        ComicApp(
          brightness: brightness,
          home: RepaintBoundary(
            key: shot,
            child: ComicBoard<String>(
              columnWidth: 300,
              columns: const [
                RawBoardColumn(id: 'todo', label: 'To do', items: ['Map']),
                RawBoardColumn(id: 'doing', label: 'Doing', items: []),
              ],
              labelOf: (task) => task,
              onMove: (_) {},
              itemBuilder: (_, task) => Text(task),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final count = tester.getRect(find.text('0'));
      final rest = await _pixels(tester, shot);
      final from = tester.getCenter(find.text('Map'));
      final card = await tester.startGesture(
        from,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 100));
      final step = (count.center + const Offset(-60, 260) - from) / 8;
      for (var i = 0; i < 8; i++) {
        await card.moveBy(step);
        await tester.pump(const Duration(milliseconds: 60));
      }
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final over = await _pixels(tester, shot);
      // Under the count, where no card is, the dots are printed.
      final dots = [
        for (var y = 0.0; y < 20; y++)
          for (var x = 0.0; x < 20; x++) over(count.left - 60 + x, 200 + y),
      ];
      expect(dots.toSet().length, greaterThan(1), reason: 'the dots');
      for (var y = count.top + 1.5; y < count.bottom - 1; y++) {
        for (final x in [count.left - 1.5, count.right + 1.5]) {
          expect(over(x, y), rest(x, y), reason: 'beside the count, at $x, $y');
        }
      }
      await card.up();
      await tester.pumpAndSettle();
    });
  }
}

typedef _PixelAt = int Function(double x, double y);

// Reads what [shot] stands on, a pixel for each logical one.
Future<_PixelAt> _pixels(WidgetTester tester, GlobalKey shot) async {
  final boundary =
      shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (width, data) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return (image.width, data!);
  }))!;
  return (double x, double y) =>
      data.getUint32((y.floor() * width + x.floor()) * 4);
}
