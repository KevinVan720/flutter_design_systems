// A key with words at the end of a page's bar ends where the page does. The
// bar let every last key run into the page's margin, as an icon key does for
// the clear room round its sign, so a key drawn round its words stood outside
// the page.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _page(
  WidgetTester tester,
  Widget key, {
  required double width,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CyberdeckApp(
      home: Directionality(
        textDirection: direction,
        child: CyberdeckScreen(
          topBar: CyberdeckAppBar(title: const Text('Garden'), actions: [key]),
          body: const SizedBox(
            key: ValueKey('page'),
            width: double.infinity,
            height: 40,
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  void onPressed() {}
  final keys = <String, Widget>{
    'the main key': CyberdeckButton.primary(
      onPressed: onPressed,
      child: const Text('Add'),
    ),
    'a key': CyberdeckButton(onPressed: onPressed, child: const Text('Add')),
    'a key with a tooltip': CyberdeckTooltip(
      message: 'Write a new job down',
      child: CyberdeckButton(onPressed: onPressed, child: const Text('Add')),
    ),
  };
  for (final MapEntry(key: name, value: key) in keys.entries) {
    for (final width in [402.0, 834.0, 1440.0]) {
      for (final direction in TextDirection.values) {
        testWidgets('$name at ${width.round()}, ${direction.name}', (
          tester,
        ) async {
          await _page(tester, key, width: width, direction: direction);
          final rtl = direction == TextDirection.rtl;
          // The end of the page under the bar.
          final page = tester.getRect(find.byKey(const ValueKey('page')));
          final end = rtl ? page.left : width - page.right;
          final box = tester.getRect(find.byType(CyberdeckButton));
          expect(
            rtl ? box.left : width - box.right,
            moreOrLessEquals(end, epsilon: 0.5),
            reason: 'the key at $box',
          );
        });
      }
    }
  }

  testWidgets('words without a ground keep their room', (tester) async {
    await _page(
      tester,
      CyberdeckButton.text(onPressed: onPressed, child: const Text('Add')),
      width: 402,
    );
    final box = tester.getRect(find.byType(CyberdeckButton));
    final page = tester.getRect(find.byKey(const ValueKey('page')));
    expect(box.right, greaterThan(page.right + 4));
  });
}
