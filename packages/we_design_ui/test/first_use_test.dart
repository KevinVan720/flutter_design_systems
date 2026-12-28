// What an app on the web draws once, unseen, so that its first menu is on time.
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';
import 'package:we_design_ui/src/first_use.dart';
import 'package:we_design_ui/src/parts/opening.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets('an app hands on what is drawn ahead', (tester) async {
    await tester.pumpWidget(const WeApp(home: Text('Today')));
    final ahead = tester.widget<RawDrawAhead>(find.byType(RawDrawAhead));
    expect(ahead.pieces, weDrawnAhead);
  });

  for (final theme in [WeThemeData.light(), WeThemeData.dark()]) {
    testWidgets('each piece is drawn, a dialog among them, and goes, '
        '${theme.colors.brightness.name}', (tester) async {
      await tester.pumpWidget(
        WeTheme(
          data: theme,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: RawDrawAhead(
              enabled: true,
              pieces: weDrawnAhead,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      final dialog = find.byType(WeOpening);
      var seen = false;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        seen = seen || dialog.evaluate().isNotEmpty;
      }
      expect(seen, isTrue);
      expect(dialog, findsNothing);
      expect(find.byType(WeSurface), findsNothing);
    });
  }
}
