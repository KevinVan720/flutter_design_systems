import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'support/stint.dart';

/// A link lays a photograph under the chats, and under nothing else.
void main() {
  setUpAll(loadFaces);

  final photograph = find.byWidgetPredicate((widget) => widget is Image && widget.image is AssetImage && (widget.image as AssetImage).assetName.endsWith('meadow.webp'));

  Future<void> open(WidgetTester tester, String link, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$link'));
    await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: stintPlain(launch, launch.createRepository()..latency = Duration.zero)));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  for (final size in const [Size(402, 874), Size(1200, 820)]) {
    testWidgets('A photograph lies under the chats alone, by the link alone, ${size.width.round()} wide', (tester) async {
      await open(tester, 'page=chats&photo=1', size);
      expect(photograph, findsOneWidget);
      for (final link in ['page=chats', 'page=today&photo=1', 'page=tasks&photo=1', 'page=chat&id=quill&photo=1']) {
        await open(tester, link, size);
        expect(photograph, findsNothing, reason: link);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('It is dimmed in the dark', (tester) async {
    ColorFilter light() => tester.widget<ColorFiltered>(find.ancestor(of: photograph, matching: find.byType(ColorFiltered)).first).colorFilter;
    await open(tester, 'page=chats&photo=1&theme=day', const Size(402, 874));
    expect(light(), const ColorFilter.matrix([1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0]));
    final day = light();
    await open(tester, 'page=chats&photo=1&theme=night', const Size(402, 874));
    expect(light(), isNot(day));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
