import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

// Tabs too long for their bar scroll along it. A screen reader still hears one
// bar whose children are its tabs: the scroll view stands round the bar, not
// between the two.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets('tabs that scroll are the children of their bar, $direction', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        PixelApp(
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: SizedBox(
                width: 200,
                child: PixelTabBar(
                  semanticLabel: 'Stages',
                  expand: true,
                  selectedIndex: 3,
                  onChanged: (_) {},
                  tabs: const [
                    PixelTab(label: Text('To do'), badge: Text('26')),
                    PixelTab(label: Text('In work'), badge: Text('7')),
                    PixelTab(label: Text('Needs you'), badge: Text('2')),
                    PixelTab(label: Text('Done'), badge: Text('70')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final bar = find.semantics
          .byPredicate((node) => node.role == SemanticsRole.tabBar)
          .evaluate()
          .single;
      expect(bar.label, 'Stages');
      final roles = <SemanticsRole>[];
      bar.visitChildren((child) {
        roles.add(child.role);
        return true;
      });
      expect(roles, List.filled(4, SemanticsRole.tab));
      semantics.dispose();
    });
  }

  testWidgets('a bar that begins or ceases to fill its line keeps its place', (
    tester,
  ) async {
    Widget bar({required bool expand}) => PixelApp(
      home: Center(
        child: SizedBox(
          width: 200,
          child: PixelTabBar(
            expand: expand,
            selectedIndex: 3,
            onChanged: (_) {},
            tabs: const [
              PixelTab(label: Text('To do')),
              PixelTab(label: Text('In work')),
              PixelTab(label: Text('Needs you')),
              PixelTab(label: Text('Done')),
            ],
          ),
        ),
      ),
    );
    ScrollPosition at() =>
        tester.state<ScrollableState>(find.byType(Scrollable).last).position;

    await tester.pumpWidget(bar(expand: true));
    await tester.pumpAndSettle();
    final was = at().pixels;
    expect(was, greaterThan(0));
    for (final expand in [false, true]) {
      await tester.pumpWidget(bar(expand: expand));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(at().pixels, was);
    }
  });
}
