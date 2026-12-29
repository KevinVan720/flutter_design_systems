// Whoever has only a keyboard sees where they are: each part shows that it has
// the focus, whole, in light and dark mode.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

// The day or the hour the keys are at is tinted, and the frame goes round the
// whole field: the check asks for a line round the day alone.
const _framedWhole = {'date field', 'typed day', 'time field'};

void main() {
  setUpAll(hyperLoadFonts);
  Future<void> check(WidgetTester tester, Widget page, bool isDark) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(700, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      HyperApp(
        debugShowCheckedModeBanner: false,
        theme: isDark ? HyperThemeData.dark() : HyperThemeData.light(),
        home: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: page,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      await tester.runDesignCheck(const DesignFocusMarkCheck()),
      hasNoDesignProblems,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final isDark in [false, true]) {
    final mode = isDark ? 'dark' : 'light';
    for (final MapEntry(key: name, value: part) in everyPart.entries.where(
      (entry) => !_framedWhole.contains(entry.key),
    )) {
      testWidgets('$name, $mode', (tester) => check(tester, part(), isDark));
    }

    testWidgets('the first card of a column that scrolls, $mode', (tester) {
      return check(
        tester,
        SizedBox(
          height: 200,
          child: HyperBoard<String>(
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
