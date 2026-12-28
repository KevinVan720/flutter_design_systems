// A segmented button keeps its face under the pointer, its chosen part and the
// others: it stands where tabs do, and nothing is laid under a name there.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the chosen segment under a pointer, ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        LacquerApp(
          debugShowCheckedModeBanner: false,
          brightness: brightness,
          home: Center(
            child: RepaintBoundary(
              key: const Key('control'),
              child: LacquerSegmentedButton(
                semanticLabel: 'Range',
                segments: const [
                  LacquerSegment(value: 'week', label: Text('Week')),
                  LacquerSegment(value: 'month', label: Text('Month')),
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
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
