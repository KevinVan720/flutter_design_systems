// An app's own font families inside Fluent 2: each reaches the text as the app names it, not behind Fluent 2's package.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      Fluent2App(
        home: Fluent2Theme(
          data: Fluent2ThemeData.lapis().copyWith(
            components: Fluent2ComponentThemes(
              secondaryButton: Fluent2Style.from(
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
              Fluent2Button(
                onPressed: () {},
                style: Fluent2Style.from(
                  textStyle: const TextStyle(fontFamily: 'Mine Button'),
                ),
                child: const Text('Bake'),
              ),
              Fluent2Button(onPressed: () {}, child: const Text('Cool')),
              Fluent2TextField(
                semanticLabel: 'Loaf',
                controller: typed,
                style: Fluent2Style.from(
                  textStyle: const TextStyle(fontFamily: 'Mine Field'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Fluent 2',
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
