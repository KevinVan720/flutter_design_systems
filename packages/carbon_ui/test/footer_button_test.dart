// The one key in a page's footer: on a phone it takes the page's width, in the
// thumb's reach, as the keys in a sheet's footer do; it had only its words' width,
// at the end. Two keys in a Wrap stand at the end as before. From 600 wide a key
// is as wide as its words.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _page(
  WidgetTester tester,
  double width,
  TextDirection direction,
  Widget footer,
) async {
  tester.view
    ..physicalSize = Size(width, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CarbonApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: direction,
        child: CarbonScreen(
          footer: footer,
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

Rect _key(WidgetTester tester, String words) => tester.getRect(
  find.ancestor(of: find.text(words), matching: find.byType(CarbonFrame)).first,
);

void main() {
  final save = CarbonButton.primary(
    onPressed: () {},
    child: const Text('Save'),
  );
  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;
    double end(Rect box) => rtl ? box.left : box.right;

    for (final (width, wide) in [
      (360.0, true),
      (402.0, true),
      (1440.0, false),
    ]) {
      testWidgets('at ${width.round()}, ${direction.name}', (tester) async {
        await _page(tester, width, direction, save);
        final page = tester.getRect(find.byKey(const ValueKey('body')));
        final key = _key(tester, 'Save');
        expect(end(key), moreOrLessEquals(end(page), epsilon: .5));
        expect(
          key.width,
          wide ? moreOrLessEquals(page.width, epsilon: .5) : lessThan(250),
        );
      });
    }

    testWidgets('two keys at 402, ${direction.name}', (tester) async {
      await _page(
        tester,
        402,
        direction,
        Wrap(
          alignment: WrapAlignment.end,
          spacing: CarbonSpacing.spacing04,
          runSpacing: CarbonSpacing.spacing03,
          children: [
            CarbonButton(onPressed: () {}, child: const Text('Undo')),
            save,
          ],
        ),
      );
      final page = tester.getRect(find.byKey(const ValueKey('body')));
      expect(
        end(_key(tester, 'Save')),
        moreOrLessEquals(end(page), epsilon: .5),
      );
      expect(_key(tester, 'Undo').top, _key(tester, 'Save').top);
    });
  }
}
