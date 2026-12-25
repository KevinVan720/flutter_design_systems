// An app's own font families inside Frosted: each reaches the text as the app names it, not behind Frosted's package.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      FrostedApp(
        theme: FrostedThemeData(
          components: FrostedComponentThemes(
            button: FrostedStyle.from(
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
            FrostedButton(
              onPressed: () {},
              style: FrostedStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Button'),
              ),
              child: const Text('Bake'),
            ),
            FrostedButton(onPressed: () {}, child: const Text('Cool')),
            FrostedTextField(
              labelText: 'Loaf',
              controller: typed,
              style: FrostedStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Field'),
              ),
            ),
          ],
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Frosted',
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
