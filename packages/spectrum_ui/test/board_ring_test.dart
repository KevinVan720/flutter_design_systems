// The ring round a column's first card is whole while the column scrolls: its
// list began at the card's edge and cut the ring at its top.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  setUpAll(spectrumLoadFonts);

  for (final isDark in [false, true]) {
    testWidgets('the ring round the first card, ${isDark ? 'dark' : 'light'}', (
      tester,
    ) async {
      await tester.pumpWidget(
        SpectrumApp(
          debugShowCheckedModeBanner: false,
          theme: isDark ? SpectrumThemeData.dark() : SpectrumThemeData.light(),
          home: Center(
            child: SizedBox(
              width: 300,
              height: 220,
              child: SpectrumBoard<String>(
                columns: const [
                  RawBoardColumn(
                    id: 'todo',
                    label: 'To do',
                    items: [
                      'Write the text',
                      'Book a room',
                      'Order paper',
                      'Call',
                    ],
                  ),
                ],
                labelOf: (item) => item,
                onMove: (_) {},
                itemBuilder: (context, item) => Text(item),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        await tester.runDesignCheck(const DesignFocusMarkCheck()),
        hasNoDesignProblems,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
