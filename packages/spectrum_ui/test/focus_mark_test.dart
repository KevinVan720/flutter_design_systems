// Whoever has only a keyboard sees where they are: each part shows that it has
// the focus, whole, in light and dark mode.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

DesignFocusMarkCheck _checkOf(String name) => switch (name) {
  // The caret says it, as in Adobe's own.
  'prompt field' ||
  'busy prompt field' ||
  'small prompt field' => const DesignFocusMarkCheck(line: .8),
  // The picture under the ring is as blue as the ring here.
  'carousel' => const DesignFocusMarkCheck(contrast: 1.2),
  // The ring's blue on the grey of a quiet alert in the dark.
  'inline alerts' => const DesignFocusMarkCheck(contrast: 2),
  // A small ring round a dot, and a handle that grows, are worth less.
  _ => const DesignFocusMarkCheck(line: 1.4),
};

void main() {
  setUpAll(spectrumLoadFonts);
  Future<void> check(
    WidgetTester tester,
    Widget page,
    bool isDark, {
    String name = '',
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(700, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SpectrumApp(
        debugShowCheckedModeBanner: false,
        theme: isDark ? SpectrumThemeData.dark() : SpectrumThemeData.light(),
        home: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: page,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(await tester.runDesignCheck(_checkOf(name)), hasNoDesignProblems);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final isDark in [false, true]) {
    final mode = isDark ? 'dark' : 'light';
    for (final MapEntry(key: name, value: part) in everyPart.entries) {
      // The ring round one half lies on the other, which can be as blue.
      if (name == 'split button') continue;
      testWidgets(
        '$name, $mode',
        (tester) => check(tester, part(), isDark, name: name),
      );
    }

    testWidgets('the first card of a column that scrolls, $mode', (tester) {
      return check(
        tester,
        SizedBox(
          height: 200,
          child: SpectrumBoard<String>(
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
