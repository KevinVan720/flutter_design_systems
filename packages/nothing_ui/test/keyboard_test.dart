// What has the keyboard is in view, and the palette's field stays in its place.
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

Widget _button(String label, VoidCallback onPressed) =>
    NothingButton(onPressed: onPressed, child: Text(label));

void main() {
  setUpAll(nothingLoadFonts);
  void window(WidgetTester tester, Size size) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
  }

  for (final part in const [
    'buttons',
    'toggle group',
    'split button',
    'link',
    'breadcrumb',
    'pagination',
  ]) {
    testWidgets('Tab brings the $part into view', (tester) async {
      window(tester, const Size(400, 500));
      await tester.pumpWidget(
        NothingApp(
          debugShowCheckedModeBanner: false,
          home: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 1; i <= 15; i++) _button('Row $i', () {}),
                everyPart[part]!(),
                for (var i = 16; i <= 30; i++) _button('Row $i', () {}),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        await tester.runDesignCheck(const DesignFocusInViewCheck()),
        hasNoDesignProblems,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final size in const [Size(402, 874), Size(1440, 900)]) {
    testWidgets("the command palette's field stays where it opened, "
        '${size.width.toInt()} wide', (tester) async {
      window(tester, size);
      await tester.pumpWidget(
        NothingApp(
          debugShowCheckedModeBanner: false,
          home: Center(
            child: Builder(
              builder: (context) => _button(
                'Open',
                () => showNothingCommandPalette(
                  context,
                  commands: [
                    for (var i = 0; i < 12; i++)
                      NothingCommand(label: 'Command $i', onPressed: () {}),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        await tester.runDesignCheck(
          const DesignPaletteFieldCheck(queries: ['11', 'zzzz']),
        ),
        hasNoDesignProblems,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
