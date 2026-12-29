// A page stands in the middle of a window wider than it, its bar and its
// footer on the same column. It stood at the window's start edge, all of it at one
// side of a wide window.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _page(
  WidgetTester tester, {
  required double width,
  TextDirection direction = TextDirection.ltr,
  AlignmentGeometry? alignment,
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
          alignment: alignment ?? Alignment.topCenter,
          topBar: CyberdeckAppBar(
            title: const Text('Garden'),
            actions: [
              CyberdeckButton(
                key: const ValueKey('key'),
                onPressed: () {},
                child: const Text('Add'),
              ),
            ],
          ),
          footer: CyberdeckButton(
            key: const ValueKey('foot'),
            onPressed: () {},
            child: const Text('Save'),
          ),
          body: const SizedBox(
            key: ValueKey('body'),
            width: double.infinity,
            height: 40,
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

Rect _rect(WidgetTester tester, String key) =>
    tester.getRect(find.byKey(ValueKey(key)));

// The bar's name, in the look's own letters.
Rect _name(WidgetTester tester) => tester.getRect(
  find.textContaining(RegExp(r'^garden$', caseSensitive: false)),
);

void main() {
  for (final width in [1440.0, 1920.0, 2560.0]) {
    for (final direction in TextDirection.values) {
      testWidgets('at ${width.round()}, ${direction.name}: in the middle, on '
          'one pair of edges', (tester) async {
        await _page(tester, width: width, direction: direction);
        final body = _rect(tester, 'body');
        final title = _name(tester);
        final rtl = direction == TextDirection.rtl;
        expect(body.width, moreOrLessEquals(1040, epsilon: 0.5));
        expect(body.center.dx, moreOrLessEquals(width / 2, epsilon: 0.5));
        for (final name in ['key', 'foot']) {
          final key = _rect(tester, name);
          expect(
            rtl ? key.left : key.right,
            moreOrLessEquals(rtl ? body.left : body.right, epsilon: 0.5),
            reason: '$name at $key, the page at $body',
          );
        }
        // The name begins with the page, or after the look's own mark.
        final own = rtl ? body.right - title.right : title.left - body.left;
        expect(own, inInclusiveRange(-0.5, 24));
      });
    }
  }

  testWidgets('at the start where its alignment says so', (tester) async {
    await _page(tester, width: 1920, alignment: AlignmentDirectional.topStart);
    expect(_rect(tester, 'body').left, lessThan(40));
  });

  testWidgets('on a phone it is as wide as the window', (tester) async {
    await _page(tester, width: 402);
    final body = _rect(tester, 'body');
    expect(body.left, moreOrLessEquals(402 - body.right, epsilon: 0.5));
    expect(body.width, greaterThan(360));
  });
}
