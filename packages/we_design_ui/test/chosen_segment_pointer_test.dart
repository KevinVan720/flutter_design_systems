// The parts of a segmented button look the same under a pointer, chosen or
// not.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('segments under a pointer, ${brightness.name}', (tester) async {
      await tester.pumpWidget(
        WeApp(
          debugShowCheckedModeBanner: false,
          brightness: brightness,
          home: Center(
            child: RepaintBoundary(
              key: const Key('control'),
              child: WeSegmentedButton<String>(
                semanticLabel: 'Range',
                segments: const [
                  WeSegment(value: 'week', label: 'Week'),
                  WeSegment(value: 'month', label: 'Month'),
                ],
                value: 'week',
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<Uint8List> drawn() async => (await tester.runAsync(() async {
        final image = await tester
            .renderObject<RenderRepaintBoundary>(
              find.byKey(const Key('control')),
            )
            .toImage();
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint8List();
      }))!;

      final rest = await drawn();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Week')));
      await tester.pumpAndSettle();
      expect(listEquals(await drawn(), rest), isTrue, reason: 'the chosen');
      await mouse.moveTo(tester.getCenter(find.text('Month')));
      await tester.pumpAndSettle();
      expect(listEquals(await drawn(), rest), isTrue, reason: 'another');
    });
  }
}
