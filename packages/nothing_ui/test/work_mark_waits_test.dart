import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

// What waits is an empty ring. Its disc had the card's own colour and no line,
// so on a card nothing was there.
void main() {
  testWidgets('work that waits is seen on a card', (tester) async {
    for (final theme in [NothingThemeData.light(), NothingThemeData.dark()]) {
      await tester.pumpWidget(
        NothingApp(
          theme: theme,
          home: const Center(
            child: NothingCard(
              child: NothingWorkMark(state: NothingWorkState.waiting),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final face = tester
          .widget<NothingSurface>(
            find.descendant(
              of: find.byType(NothingWorkMark),
              matching: find.byType(NothingSurface),
            ),
          )
          .face;
      expect(face.fill, theme.colors.card);
      expect(face.line, isNotNull);
      expect(face.line, isNot(theme.colors.card));
    }
  });
}
