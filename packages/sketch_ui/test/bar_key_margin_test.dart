// A key with words at the end of a page's bar ends where the page does. The
// bar let every last key run 8 into the page's margin, as an icon key does
// for the clear paper round its glyph, so a key with a line drawn round it
// stood 8 outside the page, close to a phone's edge.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/plain_page.dart';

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
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: sketchPages,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => SketchHost(child: child!),
      home: Directionality(
        textDirection: direction,
        child: SketchScreen(
          topBar: SketchAppBar(title: const Text('Garden'), actions: [key]),
          body: const SizedBox(
            key: ValueKey('body'),
            width: double.infinity,
            height: 40,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  void onPressed() {}
  final keys = <String, Widget>{
    'the main key': SketchButton.primary(
      onPressed: onPressed,
      child: const Text('Add a job'),
    ),
    'a key': SketchButton(onPressed: onPressed, child: const Text('Add a job')),
    'a key with a tooltip': SketchTooltip(
      message: 'Write a new job down',
      child: SketchButton(onPressed: onPressed, child: const Text('Add a job')),
    ),
  };
  for (final MapEntry(key: name, value: key) in keys.entries) {
    for (final width in [402.0, 834.0, 1440.0]) {
      for (final direction in TextDirection.values) {
        testWidgets('$name at ${width.round()}, ${direction.name}', (
          tester,
        ) async {
          await _page(tester, key, width: width, direction: direction);
          final body = tester.getRect(find.byKey(const ValueKey('body')));
          final box = tester.getRect(find.byType(SketchButton));
          final rtl = direction == TextDirection.rtl;
          expect(
            rtl ? box.left : box.right,
            moreOrLessEquals(rtl ? body.left : body.right, epsilon: 0.5),
            reason: 'the key at $box, the page at $body',
          );
        });
      }
    }
  }

  testWidgets("an icon key's glyph ends where the page does", (tester) async {
    await _page(
      tester,
      SketchIconButton(
        icon: const SketchIcon(SketchIcons.plus, key: ValueKey('glyph')),
        semanticLabel: 'Add',
        onPressed: onPressed,
      ),
      width: 402,
    );
    final body = tester.getRect(find.byKey(const ValueKey('body')));
    final glyph = tester.getRect(find.byKey(const ValueKey('glyph')));
    expect(glyph.right, moreOrLessEquals(body.right, epsilon: 2));
  });
}
