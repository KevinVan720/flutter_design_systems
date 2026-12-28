// A menu under a control at the end of a page ends where the control does, right
// to left too: from its start edge it would run past the page's.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a menu ends where its control does, ${direction.name}', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const button = Key('button');
      await tester.pumpWidget(
        Fluent2App(
          debugShowCheckedModeBanner: false,
          builder: (context, page) =>
              Directionality(textDirection: direction, child: page!),
          home: Align(
            alignment: AlignmentDirectional.topEnd,
            child: Padding(
              padding: const EdgeInsets.all(300),
              child: Builder(
                builder: (context) => Fluent2Button(
                  key: button,
                  onPressed: () => showFluent2Menu<int>(
                    context,
                    align: RawPopoverAlign.end,
                    items: const [
                      Fluent2MenuItem(0, 'Pause until tomorrow at nine'),
                      Fluent2MenuItem(1, 'Delete'),
                    ],
                  ),
                  child: const Text('More'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(button));
      await tester.pumpAndSettle();
      final key = tester.getRect(find.byKey(button));
      final menu = tester.getRect(find.byType(Fluent2Menu<int>));
      final (end, over) = direction == TextDirection.ltr
          ? (menu.right, key.right)
          : (menu.left, key.left);
      expect(menu.width, greaterThan(key.width));
      expect(end, moreOrLessEquals(over, epsilon: .5));
    });
  }
}
