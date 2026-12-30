// The part of a split button under the pointer lights up to the button's own
// outline: a round button's part was a square that stood out past its end.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets("a part lights inside a round button (${direction.name})", (
      tester,
    ) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        LacquerApp(
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: RepaintBoundary(
                key: key,
                child: LacquerSplitButton(
                  label: const Text('Save'),
                  style: LacquerStyle.from(shape: const StadiumBorder()),
                  onPressed: () {},
                  actions: [
                    LacquerSplitAction(label: 'Copy', onPressed: () {}),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final box = tester.getRect(find.byKey(key));
      Future<int Function(double x, double y)> pixels() async {
        final data = await tester.runAsync(() async {
          final image =
              await (key.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage();
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          );
          final width = image.width;
          image.dispose();
          return (data!, width);
        });
        final (ByteData bytes, width) = data!;
        return (double x, double y) =>
            bytes.getUint32((y.round() * width + x.round()) * 4);
      }

      final corners = [
        for (final x in [1.0, box.width - 2])
          for (final y in [1.0, box.height - 2]) (x, y),
      ];
      final rest = await pixels();
      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(pointer.removePointer);
      await pointer.addPointer(location: Offset.zero);
      for (final x in [16.0, box.width - 16]) {
        await pointer.moveTo(box.topLeft + Offset(x, box.height / 2));
        await tester.pumpAndSettle();
        final lit = await pixels();
        expect(
          lit(x, 5),
          isNot(rest(x, 5)),
          reason: 'the part at $x lights up',
        );
        for (final (x, y) in corners) {
          expect(lit(x, y), rest(x, y), reason: 'outside the end, at $x, $y');
        }
      }
    });
  }

  testWidgets('the keyboard lines of both parts stand as far from its ends', (
    tester,
  ) async {
    await tester.pumpWidget(
      LacquerApp(
        home: Center(
          child: LacquerSplitButton(
            label: const Text('Save'),
            onPressed: () {},
            actions: [LacquerSplitAction(label: 'Copy', onPressed: () {})],
          ),
        ),
      ),
    );
    Iterable<double> insets() => tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(LacquerSplitButton),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((paint) => paint.painter)
        .whereType<LacquerPlatePainter>()
        .where((painter) => painter.plate.linesT > 0.9)
        .map((painter) => painter.plate.linesInset);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final main = insets().single;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(insets().single, main);
  });
}
