// The one button in a page's footer: on a phone it takes the page's width, in the
// thumb's reach, as the buttons in a sheet's footer do; it had only its words'
// width, in the middle. From 600 wide it is as wide as its words, at the end
// of the page's column.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  for (final (width, wide) in [(360.0, true), (402.0, true), (1440.0, false)]) {
    for (final direction in TextDirection.values) {
      testWidgets('at ${width.round()}, ${direction.name}', (tester) async {
        tester.view
          ..physicalSize = Size(width, 844)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const body = ValueKey('body'), foot = ValueKey('foot');
        await tester.pumpWidget(
          LacquerApp(
            home: Directionality(
              textDirection: direction,
              child: LacquerScreen(
                footer: LacquerButton.primary(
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
        final button = tester.getRect(find.byKey(foot));
        final rtl = direction == TextDirection.rtl;
        expect(
          rtl ? button.left : button.right,
          moreOrLessEquals(rtl ? page.left : page.right, epsilon: .5),
        );
        expect(
          button.width,
          wide ? moreOrLessEquals(page.width, epsilon: .5) : lessThan(200),
        );
      });
    }
  }
}
