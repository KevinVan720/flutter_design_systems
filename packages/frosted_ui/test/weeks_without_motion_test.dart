// The month in the date picker's card grows by a week without an error in a theme
// that has no motion, and under Reduce Motion: an AnimatedSize of no duration asks
// for a second layout from inside its own.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

void main() {
  for (final reduced in [false, true]) {
    testWidgets(reduced ? 'under Reduce Motion' : 'in a theme without motion', (
      tester,
    ) async {
      final theme = FrostedThemeData.from(
        accent: const Color(0xFF5B50E6),
        brightness: Brightness.light,
      );
      await tester.pumpWidget(
        FrostedApp(
          theme: reduced ? theme : theme.copyWith(motion: FrostedMotion.still),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: child!,
          ),
          home: Center(
            child: Builder(
              builder: (context) => FrostedButton(
                onPressed: () => showFrostedDatePicker(
                  context,
                  initialDate: DateTime(2026, 4, 9),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      // April 2026 has five weeks, May six.
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pumpAndSettle();
      expect(find.text('31'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
