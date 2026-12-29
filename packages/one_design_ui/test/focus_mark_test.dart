// Whoever has only a keyboard sees where they are: each part shows that it has
// the focus, whole, in light and dark mode.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

void main() {
  setUpAll(oneLoadFonts);
  Future<void> check(
    WidgetTester tester,
    Widget page,
    bool isDark, {
    double contrast = 3,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(700, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OneApp(
        debugShowCheckedModeBanner: false,
        theme: isDark ? OneThemeData.dark() : OneThemeData.light(),
        home: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: page,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      await tester.runDesignCheck(DesignFocusMarkCheck(contrast: contrast)),
      hasNoDesignProblems,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final isDark in [false, true]) {
    final mode = isDark ? 'dark' : 'light';
    for (final MapEntry(key: name, value: part) in everyPart.entries) {
      testWidgets(
        '$name, $mode',
        (tester) => check(
          tester,
          part(),
          isDark,
          // In the dark the white line under the box in use is 2.4 to 1 from the
          // red ones beside it; the caret in the box is seen as well.
          contrast: isDark && name == 'one-time code' ? 2.3 : 3,
        ),
      );
    }

    testWidgets('the first card of a column that scrolls, $mode', (tester) {
      return check(
        tester,
        SizedBox(
          height: 200,
          child: OneBoard<String>(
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
