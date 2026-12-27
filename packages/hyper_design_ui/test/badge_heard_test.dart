import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

// The count on a place in HyperScaffold's bar was drawn, and not heard.
void main() {
  // The bar adds which place of how many it is.
  Finder heard(String name) => find.bySemanticsLabel(RegExp('^$name\nTab'));

  Future<void> show(WidgetTester tester, Size size, String? said) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      HyperApp(
        home: HyperScaffold(
          destinations: [
            HyperDestination(
              icon: const HyperIcon(HyperIcons.homeOutline),
              label: 'Today',
              badge: '3',
              badgeLabel: said,
            ),
            const HyperDestination(
              icon: HyperIcon(HyperIcons.checklistOutline),
              label: 'Tasks',
            ),
          ],
          selectedIndex: 1,
          onDestinationSelected: (_) {},
          body: const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(402, 874), Size(1440, 900)]) {
    testWidgets('a badge is heard at ${size.width.round()}', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, size, null);
      expect(heard('Today, 3'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      await show(tester, size, '3 questions');
      expect(heard('Today, 3 questions'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(heard('Tasks'), findsOneWidget);
      semantics.dispose();
    });
  }
}
