// The frame of a toggle group shows on all four sides, also where no toggle is
// chosen.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a toggle group in its frame, ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        LacquerApp(
          debugShowCheckedModeBanner: false,
          brightness: brightness,
          home: Center(
            child: RepaintBoundary(
              key: const Key('toggles'),
              child: LacquerToggleGroup<int>(
                semanticLabel: 'Cover',
                toggles: const [
                  LacquerToggle(value: 7, label: Text('Plate 7')),
                  LacquerToggle(value: 8, label: Text('Plate 8')),
                ],
                selected: const {},
                onSelectionChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final box = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('toggles')),
      );
      final pixels = (await tester.runAsync(() async {
        final image = await box.toImage();
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint32List();
      }))!;
      final width = box.size.width.ceil(), height = box.size.height.ceil();
      int at(int x, int y) => pixels[y * width + x];
      final across = width ~/ 4, down = height ~/ 2;
      final face = at(across, 4);
      final sides = {
        'top': at(across, 0),
        'foot': at(across, height - 1),
        'start': at(0, down),
        'end': at(width - 1, down),
      };
      for (final MapEntry(key: side, value: colour) in sides.entries) {
        expect(colour, isNot(face), reason: side);
      }
    });
  }
}
