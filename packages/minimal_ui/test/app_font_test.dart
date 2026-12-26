// An app's own font families inside Minimal: each reaches the text as the app names it, not behind Minimal's package.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      MinimalApp(
        home: MinimalTheme(
          data: MinimalThemeData.standard().copyWith(
            components: MinimalComponentThemes(
              primaryButton: MinimalStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Theme'),
              ),
            ),
          ),
          child: Column(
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
              MinimalButton(
                onPressed: () {},
                style: MinimalStyle.from(
                  textStyle: const TextStyle(fontFamily: 'Mine Button'),
                ),
                child: const Text('Bake'),
              ),
              MinimalButton(onPressed: () {}, child: const Text('Cool')),
              // A boxed field wears the control's own style; a bare one takes one.
              MinimalTextField(
                bare: true,
                controller: typed,
                textStyle: const TextStyle(fontFamily: 'Mine Field'),
              ),
            ],
          ),
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Minimal',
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
