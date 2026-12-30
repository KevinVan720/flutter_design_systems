// The part of a split button under the pointer is washed up to the button's
// drawn line: in a round button the wash was a square that stood out past it.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets("a part is washed inside a round button (${direction.name})", (
      tester,
    ) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        SketchApp(
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: RepaintBoundary(
                key: key,
                child: SketchSplitButton(
                  label: const Text('Save'),
                  style: SketchStyle.from(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  onPressed: () {},
                  actions: [SketchSplitAction(label: 'Copy', onPressed: () {})],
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
}
