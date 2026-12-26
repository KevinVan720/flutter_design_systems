// An app's own font families inside Sketch: each reaches the text as the app names it, not behind Sketch's package.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      SketchApp(
        theme: SketchThemeData.light().copyWith(
          buttonStyle: SketchStyle.from(
            textStyle: const TextStyle(fontFamily: 'Mine Theme'),
          ),
        ),
        home: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Oat loaf',
              style: TextStyle(
                fontFamily: 'Mine',
                fontFamilyFallback: ['Mine Arabic'],
              ),
            ),
            const Text(
              'Rye loaf',
              style: TextStyle(fontFamily: 'Mine', package: 'my_fonts'),
            ),
            SketchButton(
              onPressed: () {},
              style: SketchStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Button'),
              ),
              child: const Text('Bake'),
            ),
            SketchButton(onPressed: () {}, child: const Text('Cool')),
            SketchTextField(
              labelText: 'Loaf',
              controller: typed,
              style: SketchStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Field'),
              ),
            ),
          ],
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Sketch',
        families: [
          'Mine',
          'Mine Arabic',
          'packages/my_fonts/Mine',
          'Mine Button',
          'Mine Theme',
          'Mine Field',
        ],
      ),
    );
    expect(report, hasNoDesignProblems);
  });
}
