// What an app on the web draws once, unseen, so that its first menu is on time.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ant_design_ui/src/first_use.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets('an app hands on what is drawn ahead', (tester) async {
    await tester.pumpWidget(const AntApp(home: Text('Today')));
    final ahead = tester.widget<RawDrawAhead>(find.byType(RawDrawAhead));
    expect(ahead.pieces, antDrawnAhead);
  });

  for (final theme in [AntThemeData.light(), AntThemeData.dark()]) {
    testWidgets('each piece is drawn and goes, '
        '${theme.colors.brightness.name}', (tester) async {
      await tester.pumpWidget(
        AntTheme(
          data: theme,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: RawDrawAhead(
              enabled: true,
              pieces: antDrawnAhead,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      var seen = false;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        seen = seen || find.byType(AntSurface).evaluate().isNotEmpty;
      }
      expect(seen, isTrue);
      expect(find.byType(AntSurface), findsNothing);
    });
  }
}
