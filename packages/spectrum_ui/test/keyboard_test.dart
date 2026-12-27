// What has the keyboard is in view, and the palette's field stays in its place.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

Widget _button(String label, VoidCallback onPressed) =>
    SpectrumButton(onPressed: onPressed, child: Text(label));

void main() {
  setUpAll(spectrumLoadFonts);
  void window(WidgetTester tester, Size size) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
  }

  for (final part in const [
    'buttons',
    'toggle button group',
    'split button',
    'links',
    'breadcrumbs',
    'pagination',
  ]) {
    testWidgets('Tab brings the $part into view', (tester) async {
      window(tester, const Size(400, 500));
      await tester.pumpWidget(
        SpectrumApp(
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
        SpectrumApp(
          debugShowCheckedModeBanner: false,
          home: Center(
            child: Builder(
              builder: (context) => _button(
                'Open',
                () => showSpectrumCommandPalette(
                  context,
                  commands: [
                    for (var i = 0; i < 12; i++)
                      SpectrumCommand(label: 'Command $i', onPressed: () {}),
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
