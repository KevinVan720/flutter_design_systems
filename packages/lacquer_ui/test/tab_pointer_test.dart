// Under a mouse a tab answers with its words alone, and the chosen one not at
// all.
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a tab under a mouse, ${brightness.name}', (tester) async {
      await tester.pumpWidget(
        LacquerApp(
          brightness: brightness,
          debugShowCheckedModeBanner: false,
          home: Center(
            child: RepaintBoundary(
              key: const Key('tabs'),
              child: LacquerTabBar<int>(
                tabs: const [
                  LacquerSegment(value: 0, label: Text('Projects')),
                  LacquerSegment(value: 1, label: Text('Team')),
                ],
                value: 0,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final all = tester.getRect(find.byKey(const Key('tabs')));

      Future<Uint32List> drawn() async => (await tester.runAsync(() async {
        final image = await tester
            .renderObject<RenderRepaintBoundary>(find.byKey(const Key('tabs')))
            .toImage();
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint32List();
      }))!;

      final rest = await drawn();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Team')));
      await tester.pumpAndSettle();
      final under = await drawn();
      final words = tester
          .getRect(find.text('Team'))
          .shift(-all.topLeft)
          .inflate(1);
      final width = under.length ~/ all.height.ceil();
      var inWords = 0;
      for (var i = 0; i < under.length; i++) {
        if (under[i] == rest[i]) continue;
        final at = Offset(i % width + .5, i ~/ width + .5);
        expect(words.contains(at), isTrue, reason: '$at beside $words');
        inWords++;
      }
      expect(inWords, greaterThan(0));

      await mouse.moveTo(tester.getCenter(find.text('Projects')));
      await tester.pumpAndSettle();
      expect(listEquals(await drawn(), rest), isTrue, reason: 'the chosen');
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
