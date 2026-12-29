// The one key in a page's footer: on a phone it is as wide as the page, in the
// thumb's reach; from 600 wide as wide as its words, at the end of the page's
// column.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

void main() {
  for (final (width, wide) in [
    (360.0, true),
    (402.0, true),
    (700.0, false),
    (1440.0, false),
  ]) {
    for (final scroll in [true, false]) {
      for (final direction in TextDirection.values) {
        testWidgets('at ${width.round()}, ${direction.name}, '
            'the page ${scroll ? 'scrolls' : 'stands'}', (tester) async {
          tester.view
            ..physicalSize = Size(width, 844)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          const body = ValueKey('body'), foot = ValueKey('foot');
          await tester.pumpWidget(
            SketchApp(
              home: Directionality(
                textDirection: direction,
                child: SketchScreen(
                  scroll: scroll,
                  footer: SketchButton.primary(
                    key: foot,
                    onPressed: () {},
                    child: const Text('Save'),
                  ),
                  body: const Align(
                    alignment: Alignment.topCenter,
                    heightFactor: 1,
                    child: SizedBox(
                      key: body,
                      width: double.infinity,
                      height: 40,
                    ),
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
}
