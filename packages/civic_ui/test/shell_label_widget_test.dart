import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final width in [402.0, 834.0, 1440.0]) {
    testWidgets("a place shows its own label in the app's shell, $width wide", (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        CivicApp(
          home: CivicAppShell(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            destinations: const [
              CivicNavigationDestination(
                icon: SizedBox.square(dimension: 24),
                label: 'Today, three questions',
                labelWidget: Text('Today'),
              ),
              CivicNavigationDestination(
                icon: SizedBox.square(dimension: 24),
                label: 'Time',
              ),
            ],
            child: const SizedBox.expand(),
          ),
        ),
      );
      expect(find.text('Today'), findsOne);
      expect(find.text('Today, three questions'), findsNothing);
      // What is heard is the name in full.
      expect(
        find.bySemanticsLabel(RegExp('^Today, three questions')),
        findsOne,
      );
      semantics.dispose();
    });
  }
}
