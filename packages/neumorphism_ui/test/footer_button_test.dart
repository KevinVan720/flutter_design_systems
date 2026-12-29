// The one button in a page's footer: on a phone it takes the page's width, as the buttons in a sheet's
// footer do, from 600 wide it is as
// wide as its words, at the end of the page's column.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicApp(
            home: Directionality(
              textDirection: direction,
              child: NeumorphicScaffold(
                footer: NeumorphicButton(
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
          width < 600
              ? moreOrLessEquals(page.width, epsilon: .5)
              : lessThan(200),
        );
      });
    }
  }
}
