// The ring round a column's first card is whole while the column scrolls: its
// list began at the card's edge and cut the ring at its top.
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  setUpAll(antLoadFonts);

  for (final isDark in [false, true]) {
    testWidgets('the ring round the first card, ${isDark ? 'dark' : 'light'}', (
      tester,
    ) async {
      await tester.pumpWidget(
        AntApp(
          debugShowCheckedModeBanner: false,
          theme: isDark ? AntThemeData.dark() : AntThemeData.light(),
          home: Center(
            child: SizedBox(
              width: 300,
              height: 220,
              child: AntBoard<String>(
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
        // Ant Design's own ring is 3 wide and a light blue.
        await tester.runDesignCheck(const DesignFocusMarkCheck(contrast: 1.3)),
        hasNoDesignProblems,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
