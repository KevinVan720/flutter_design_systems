// A page stands in the middle of a window wider than it, its bar on the same column. It stood at the window's start edge, all of it at one
// side of a wide window.
import 'package:terminal_ui/terminal_ui.dart';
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
    TermApp(
      home: Directionality(
        textDirection: direction,
        child: TermScreen(
          maxCols: 100,
          alignment: alignment ?? Alignment.topCenter,
          title: const Text('garden'),
          actions: [TermButton(label: const Text('add'), onPressed: () {})],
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
        final cell = TermThemeData.dark().grid.cellWidth;
        expect(body.width, moreOrLessEquals(100 * cell, epsilon: 0.5));
        // In the middle, to a cell: it keeps to the grid.
        expect(body.center.dx, moreOrLessEquals(width / 2, epsilon: cell));
        final before = rtl ? width - body.right : body.left;
        expect(
          (before / cell).roundToDouble() * cell,
          moreOrLessEquals(before, epsilon: 0.01),
        );
        expect(
          rtl ? title.right : title.left,
          moreOrLessEquals(rtl ? body.right : body.left, epsilon: 0.5),
        );
        final key = tester.getRect(find.byType(TermButton));
        expect(
          rtl ? key.left : key.right,
          moreOrLessEquals(rtl ? body.left : body.right, epsilon: 0.5),
        );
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
    expect(body.left, moreOrLessEquals(402 - body.right, epsilon: 9));
    expect(body.width, greaterThan(380));
  });
}
