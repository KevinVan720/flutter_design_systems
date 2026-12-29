// The one button in a page's footer: on a phone it is as wide as the page, from
// 600 wide as wide as its words, at the end of the page's column. What is
// measured is the button's face, not the box it is laid out in.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

void main() {
  for (final width in [360.0, 402.0, 640.0, 834.0, 1440.0]) {
    for (final direction in TextDirection.values) {
      testWidgets('at ${width.round()}, ${direction.name}', (tester) async {
        tester.view
          ..physicalSize = Size(width, 844)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const body = ValueKey('body'), foot = ValueKey('foot');
        await tester.pumpWidget(
          FrostedApp(
            home: Directionality(
              textDirection: direction,
              child: FrostedScaffold(
                footer: FrostedButton(
                  key: foot,
                  onPressed: () {},
                  child: const Text('Save'),
                ),
                body: const SizedBox(
                  key: body,
                  width: double.infinity,
                  height: 40,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final page = tester.getRect(find.byKey(body));
        final face = tester.getRect(
          find
              .descendant(
                of: find.byKey(foot),
                matching: find.byWidgetPredicate(
                  (w) => w is Semantics && (w.properties.button ?? false),
                ),
              )
              .first,
        );
        final rtl = direction == TextDirection.rtl;
        // On a computer the footer floats on a slab, its button 10 inside it.
        final inside = width < 1024 ? 0 : 10;
        expect(
          rtl ? face.left - page.left : page.right - face.right,
          moreOrLessEquals(inside.toDouble(), epsilon: .5),
        );
        expect(
          face.width,
          width < 600
              ? moreOrLessEquals(page.width, epsilon: .5)
              : lessThan(200),
        );
      });
    }
  }
}
