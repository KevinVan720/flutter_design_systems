// A key with words in a page's bar stays on the page where the window is narrow
// and the text large. The bar gave it all the width its words asked for, and it
// ran 80 over the page's end.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final pushed in [false, true]) {
      testWidgets(
        'at 360 with text at 200 %, ${pushed ? 'a pushed page' : 'a root'}, '
        '${direction.name}',
        (tester) async {
          tester.view
            ..physicalSize = const Size(360, 780)
            ..devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          await tester.pumpWidget(
            NeumorphicApp(
              home: Directionality(
                textDirection: direction,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: NeumorphicAppBar(
                    leading: pushed ? const NeumorphicBackButton() : null,
                    title: const Text('Warmth'),
                    actions: [
                      NeumorphicButton.filled(
                        onPressed: () {},
                        child: const Text('Leave home'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final key = tester.getRect(find.byType(NeumorphicButton));
          expect(key.left, greaterThanOrEqualTo(0));
          expect(key.right, lessThanOrEqualTo(360));
        },
      );
    }
  }
}
