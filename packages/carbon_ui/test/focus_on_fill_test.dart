// The ring of the keyboard's focus is seen on a dark button too: a line in the background's colour lies within it.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the button that leads to a list\'s end, ${brightness.name}', (
      tester,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        CarbonApp(
          brightness: brightness,
          home: CarbonFollowEnd(
            controller: scroll,
            child: ListView(
              controller: scroll,
              children: const [SizedBox(height: 4000)],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      scroll.jumpTo(0);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CarbonIconButton), findsOneWidget);
      expect(
        await tester.runDesignCheck(const DesignFocusMarkCheck()),
        hasNoDesignProblems,
      );
    });
  }
}
