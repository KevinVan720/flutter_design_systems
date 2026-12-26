// An app's own font families inside Brutal: each reaches the text as the app names it, not behind Brutal's package.
import 'package:flutter_test/flutter_test.dart';
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      BrutalApp(
        theme: BrutalThemeData.light().copyWith(
          framedButtonStyle: BrutalStyle.from(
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
            BrutalButton(
              onPressed: () {},
              style: BrutalStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Button'),
              ),
              child: const Text('Bake'),
            ),
            BrutalButton(onPressed: () {}, child: const Text('Cool')),
            BrutalTextField(
              labelText: 'Loaf',
              controller: typed,
              style: BrutalStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Field'),
              ),
            ),
          ],
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Brutal',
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
