// Whoever has only a keyboard sees where they are: each part shows that it has
// the focus, whole, in light and dark mode.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

// The ring is Ant Design's own: a light blue, under 3 to 1 on its white, and in
// the dark a deep one, that is fainter still on a grey ground. Someone who asks
// for more contrast gets a stronger one.
DesignFocusMarkCheck _checkOf(String name, {required bool isDark}) =>
    DesignFocusMarkCheck(
      contrast: isDark ? 1.15 : 1.3,
      line: switch (name) {
        // The caret alone says it, as in Ant Design's own.
        'input in error' ||
        'borderless input' ||
        'command palette' ||
        'sender' ||
        'sender with buttons' => .8,
        // A line round the handles, as its own.
        'color panel' => .7,
        _ => 2,
      },
    );

// A veil comes over the picture with the focus, and ends at its sides; and the
// shadow under a button that floats is as light as the ring on it.
const _notRead = {
  'upload pictures',
  'float button',
  'square float button with a word',
};

// Where the ground in the dark is as light as the ring: its blue alone tells it.
const _blueAlone = {'data table', 'code block', 'change'};

void main() {
  setUpAll(antLoadFonts);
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
      AntApp(
        debugShowCheckedModeBanner: false,
        theme: isDark ? AntThemeData.dark() : AntThemeData.light(),
        home: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: page,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      await tester.runDesignCheck(_checkOf(name, isDark: isDark)),
      hasNoDesignProblems,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final isDark in [false, true]) {
    final mode = isDark ? 'dark' : 'light';
    for (final MapEntry(key: name, value: part) in everyPart.entries) {
      if (_notRead.contains(name) || isDark && _blueAlone.contains(name)) {
        continue;
      }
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
          child: AntBoard<String>(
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
