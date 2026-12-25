// An app's own font families inside Gloss: each reaches the text as the app names it, not behind Gloss's package.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      GlossApp(
        theme: GlossThemeData.light().copyWith(
          buttonStyle: GlossStyle.from(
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
            GlossButton(
              onPressed: () {},
              style: GlossStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Button'),
              ),
              child: const Text('Bake'),
            ),
            GlossButton(onPressed: () {}, child: const Text('Cool')),
            GlossTextField(
              labelText: 'Loaf',
              controller: typed,
              style: GlossStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Field'),
              ),
            ),
          ],
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Gloss',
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
