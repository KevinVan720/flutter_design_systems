// A segmented button and a phone's navigation bar look the same under a mouse as
// without one, as they do on a phone. A press shows.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

void main() {
  final parts = <String, (Widget, List<String>)>{
    'segmented button': (
      ComicSegmentedButton<String>(
        semanticLabel: 'Range',
        segments: const [
          ComicButtonSegment('week', 'Week'),
          ComicButtonSegment('month', 'Month'),
        ],
        value: 'week',
        onChanged: (_) {},
      ),
      ['Week', 'Month'],
    ),
    'navigation bar': (
      ComicNavigationBar(
        destinations: const [
          ComicNavItem(
            label: 'Today',
            short: 'Today',
            icon: SizedBox.square(dimension: 9),
          ),
          ComicNavItem(
            label: 'Plan',
            short: 'Plan',
            icon: SizedBox.square(dimension: 9),
          ),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
      ['TODAY', 'PLAN'],
    ),
  };
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: (part, words)) in parts.entries) {
      testWidgets('a $name under a mouse, ${brightness.name}', (tester) async {
        await tester.pumpWidget(
          ComicApp(
            debugShowCheckedModeBanner: false,
            brightness: brightness,
            home: Center(
              child: RepaintBoundary(key: const Key('control'), child: part),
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
        for (final word in words) {
          await mouse.moveTo(tester.getCenter(find.text(word)));
          await tester.pumpAndSettle();
          expect(listEquals(await drawn(), rest), isTrue, reason: word);
        }
        await mouse.down(tester.getCenter(find.text(words.last)));
        await tester.pumpAndSettle();
        expect(listEquals(await drawn(), rest), isFalse, reason: 'a press');
        await mouse.up();
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }
}
