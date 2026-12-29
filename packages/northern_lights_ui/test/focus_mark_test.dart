// Whoever has only a keyboard sees where they are: each part shows that it has
// the focus, whole, in light and dark mode.
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

void main() {
  setUpAll(auroraLoadFonts);
  Future<void> check(WidgetTester tester, Widget page, bool isDark) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(700, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AuroraApp(
        debugShowCheckedModeBanner: false,
        theme: isDark ? AuroraThemeData.dark() : AuroraThemeData.light(),
        home: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: page,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      await tester.runDesignCheck(
        // A thin line, or the pad of a date's part, by design.
        const DesignFocusMarkCheck(contrast: 1.5, line: .8),
      ),
      hasNoDesignProblems,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final isDark in [false, true]) {
    final mode = isDark ? 'dark' : 'light';
    for (final MapEntry(key: name, value: part) in everyPart.entries) {
      testWidgets('$name, $mode', (tester) => check(tester, part(), isDark));
    }

    testWidgets('the first card of a column that scrolls, $mode', (tester) {
      return check(
        tester,
        SizedBox(
          height: 200,
          child: AuroraBoard<String>(
            columns: const [
              RawBoardColumn(
                id: 'todo',
                label: 'To do',
                items: ['Write the text', 'Book a room', 'Order paper', 'Call'],
              ),
            ],
            labelOf: (item) => item,
            onMove: (_) {},
            itemBuilder: (context, item) => Text(item),
          ),
        ),
        isDark,
      );
    });
  }
}
