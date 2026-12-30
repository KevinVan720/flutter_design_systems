import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

/// The count of a place in the bar lies on its icon's corner, and leaves the
/// icon to be seen.
void main() {
  const sign = Key('sign');

  for (final direction in TextDirection.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('a count leaves the icon under it to be seen: '
          '${direction.name}, text ${scale.round()}', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(402, 874);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          NeumorphicApp(
            home: Directionality(
              textDirection: direction,
              child: MediaQuery.withClampedTextScaling(
                minScaleFactor: scale,
                maxScaleFactor: scale,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: NeumorphicNavigationBar(
                    selectedIndex: 0,
                    onDestinationSelected: (_) {},
                    items: const [
                      NeumorphicNavItem(
                        label: Text('Today'),
                        icon: SizedBox.square(key: sign, dimension: 22),
                        badge: Text('3'),
                      ),
                      NeumorphicNavItem(
                        label: Text('Tasks'),
                        icon: SizedBox.square(dimension: 22),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final icon = tester.getRect(find.byKey(sign));
        final count = tester.getRect(
          find
              .ancestor(of: find.text('3'), matching: find.byType(Container))
              .first,
        );
        final over = icon.intersect(count);
        expect(over.width, greaterThan(0), reason: 'it hangs on the icon');
        expect(
          over.width * over.height / (icon.width * icon.height),
          lessThan(.2),
        );
        expect(count.contains(icon.center), isFalse);
      });
    }
  }
}
