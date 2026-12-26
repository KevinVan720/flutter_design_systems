// An app's own font families inside Studio: each reaches the text as the app names it, not behind Studio's package.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      StudioApp(
        theme: StudioThemeData.light().copyWith(
          components: StudioComponentThemes(
            button: StudioStyle.from(
              textStyle: const TextStyle(fontFamily: 'Mine Theme'),
            ),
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
            StudioButton(
              const Text('Bake'),
              onPressed: () {},
              style: StudioStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Button'),
              ),
            ),
            StudioButton(const Text('Cool'), onPressed: () {}),
            StudioTextField(
              labelText: 'Loaf',
              controller: typed,
              style: StudioStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Field'),
              ),
            ),
          ],
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Studio',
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
