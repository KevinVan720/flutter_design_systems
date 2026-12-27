// What an app on the web draws once, unseen, so that its first menu is on time.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:spectrum_ui/src/first_use.dart';
import 'package:spectrum_ui/src/parts/opening.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets('an app hands on what is drawn ahead', (tester) async {
    await tester.pumpWidget(const SpectrumApp(home: Text('Today')));
    final ahead = tester.widget<RawDrawAhead>(find.byType(RawDrawAhead));
    expect(ahead.pieces, spectrumDrawnAhead);
    expect(ahead.windowPieces, spectrumDrawnAheadOnWindow);
  });

  for (final theme in [SpectrumThemeData.light(), SpectrumThemeData.dark()]) {
    testWidgets('each piece is drawn, a dialog among them, and goes, '
        '${theme.colors.brightness.name}', (tester) async {
      await tester.pumpWidget(
        SpectrumTheme(
          data: theme,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: RawDrawAhead(
              enabled: true,
              pieces: spectrumDrawnAhead,
              windowPieces: spectrumDrawnAheadOnWindow,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      final dialog = find.byType(SpectrumOpening);
      var seen = false;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        seen = seen || dialog.evaluate().isNotEmpty;
      }
      expect(seen, isTrue);
      expect(dialog, findsNothing);
      expect(find.byType(SpectrumSurface), findsNothing);
    });
  }
}
