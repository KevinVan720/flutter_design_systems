// The one button in a page's footer: on a phone it takes the page's width, as the buttons in a sheet's
// footer do, from 600 wide it is as
// wide as its words, at the end of the page's column. What fills a width, a
// field or a row of keys, fills the column on a tablet, and 360 of it on a
// desk: a comment's field was 360 wide on a tablet too.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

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
          StudioApp(
            home: Directionality(
              textDirection: direction,
              child: StudioScreen(
                footer: StudioButton(
                  const Text('Save'),
                  key: foot,
                  onPressed: () {},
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
        final button = tester.getRect(find.byKey(foot));
        final rtl = direction == TextDirection.rtl;
        expect(
          rtl ? button.left : button.right,
          moreOrLessEquals(rtl ? page.left : page.right, epsilon: .5),
        );
        expect(
          button.width,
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
      for (final (kind, footer) in [
        ('a field', const StudioTextField(key: foot, labelText: 'Comment')),
        (
          'a row of keys',
          Row(
            key: foot,
            children: [
              for (final words in ['Cancel', 'Save'])
                Expanded(child: StudioButton(Text(words), onPressed: () {})),
            ],
          ),
        ),
      ]) {
        await tester.pumpWidget(
          StudioApp(
            home: StudioScreen(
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
        final rect = tester.getRect(find.byKey(foot));
        expect(
          rect.right,
          moreOrLessEquals(page.right, epsilon: .5),
          reason: kind,
        );
        expect(
          rect.width,
          moreOrLessEquals(width < 1024 ? page.width : 360, epsilon: .5),
          reason: kind,
        );
      }
    });
  }
}
