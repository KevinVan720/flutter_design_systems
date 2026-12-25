// An app's own font families inside Retro Desktop: each reaches the text as the app names it, not behind Retro Desktop's package.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      RetroDesktopApp(
        theme: RetroDesktopThemeData.classic().copyWith(
          components: RetroDesktopComponentThemes(
            button: RetroDesktopStyle.from(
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
            RetroDesktopButton(
              const Text('Bake'),
              onPressed: () {},
              style: RetroDesktopStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Button'),
              ),
            ),
            RetroDesktopButton(const Text('Cool'), onPressed: () {}),
            RetroDesktopTextField(
              labelText: 'Loaf',
              controller: typed,
              style: RetroDesktopStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Field'),
              ),
            ),
          ],
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Retro Desktop',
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
