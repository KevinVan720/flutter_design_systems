// An app's own font families inside Civic: each reaches the text as the app names it, not behind Civic's package.
import 'package:flutter_test/flutter_test.dart';
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      CivicApp(
        theme: CivicThemeData.light().copyWith(
          secondaryButtonStyle: CivicStyle.from(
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
            CivicButton.secondary(
              onPressed: () {},
              style: CivicStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Button'),
              ),
              child: const Text('Bake'),
            ),
            CivicButton.secondary(onPressed: () {}, child: const Text('Cool')),
            CivicTextField(
              labelText: 'Loaf',
              controller: typed,
              style: CivicStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Field'),
              ),
            ),
          ],
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Civic',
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
