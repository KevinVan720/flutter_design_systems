// An app's own font families inside Material Expressive: each reaches the text as the app names it, not behind Material Expressive's package.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      ExpressiveApp(
        theme: ExpressiveThemeData.baseline().copyWith(
          filledButtonTheme: const ExpressiveComponentThemeData(
            textStyle: WidgetStatePropertyAll(
              TextStyle(fontFamily: 'Mine Theme'),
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
            ExpressiveFilledButton(
              onPressed: () {},
              style: const ExpressiveComponentThemeData(
                textStyle: WidgetStatePropertyAll(
                  TextStyle(fontFamily: 'Mine Button'),
                ),
              ),
              child: const Text('Bake'),
            ),
            ExpressiveFilledButton(onPressed: () {}, child: const Text('Cool')),
            ExpressiveTextField(
              labelText: 'Loaf',
              controller: typed,
              style: const ExpressiveComponentThemeData(
                textStyle: WidgetStatePropertyAll(
                  TextStyle(fontFamily: 'Mine Field'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Material Expressive',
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
