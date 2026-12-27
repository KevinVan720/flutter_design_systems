import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  testWidgets('a place says the count on its icon, on every window', (
    tester,
  ) async {
    for (final width in [400.0, 800.0, 1200.0]) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 800);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        StreamlineApp(
          home: StreamlineScaffold(
            destinations: const [
              StreamlineDestination(
                icon: StreamlineBadge(
                  label: '3',
                  child: StreamlineIcon(StreamlineIcons.home),
                ),
                label: 'Today',
                semanticLabel: 'Today, 3 questions',
              ),
              StreamlineDestination(
                icon: StreamlineIcon(StreamlineIcons.list),
                label: 'Tasks',
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.semantics.byLabel(RegExp('^Today, 3 questions')), findsOne);
      expect(find.semantics.byLabel(RegExp('^Tasks')), findsOne);
      // Drawn it is its name.
      expect(find.text('Today'), findsOneWidget);
    }
  });
}
