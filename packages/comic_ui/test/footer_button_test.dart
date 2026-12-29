// The one button in a page's footer: on a phone it is as wide as the page, from
// 600 wide as wide as its words, at the end of the page's column. What is
// measured is the button's face, not the box it is laid out in. What fills a
// width, a field or a button with `expand`, fills the page's column there, and
// 360 of it on a desktop: on a tablet a comment's field was 360 wide too.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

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
          ComicApp(
            home: Directionality(
              textDirection: direction,
              child: ComicScaffold(
                footer: ComicButton.filled(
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
        expect(
          rtl ? face.left - page.left : page.right - face.right,
          moreOrLessEquals(0, epsilon: .5),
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

  for (final width in [600.0, 834.0, 1023.0, 1024.0]) {
    testWidgets('what fills a width, at ${width.round()}', (tester) async {
      tester.view
        ..physicalSize = Size(width, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const body = ValueKey('body'), foot = ValueKey('foot');
      final button = find
          .descendant(
            of: find.byKey(foot),
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && (w.properties.button ?? false),
            ),
          )
          .first;
      for (final (kind, footer, part, fills) in [
        (
          'a button',
          ComicButton.filled(
            key: foot,
            onPressed: () {},
            child: const Text('Save'),
          ),
          button,
          false,
        ),
        (
          'a button with expand',
          ComicButton.filled(
            key: foot,
            expand: true,
            onPressed: () {},
            child: const Text('Save'),
          ),
          button,
          true,
        ),
        (
          'a field',
          const ComicTextField(key: foot, labelText: 'Comment'),
          find.byKey(foot),
          true,
        ),
      ]) {
        await tester.pumpWidget(
          ComicApp(
            home: ComicScaffold(
              footer: footer,
              body: const SizedBox(
                key: body,
                width: double.infinity,
                height: 40,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final page = tester.getRect(find.byKey(body));
        final rect = tester.getRect(part);
        expect(
          rect.right,
          moreOrLessEquals(page.right, epsilon: .5),
          reason: kind,
        );
        expect(
          rect.width,
          fills
              ? moreOrLessEquals(width < 1024 ? page.width : 360, epsilon: .5)
              : lessThan(200),
          reason: kind,
        );
      }
    });
  }
}
