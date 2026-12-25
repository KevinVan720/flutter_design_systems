// An app's own font families inside Polariscope: each reaches the text as the app names it, not behind Polariscope's package.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    await tester.pumpWidget(
      PolariscopeApp(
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
            PolariscopeButton(
              onPressed: () {},
              child: const Text(
                'Bake',
                style: TextStyle(fontFamily: 'Mine Button'),
              ),
            ),
          ],
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Polariscope',
        families: [
          'Mine',
          'Mine Arabic',
          'packages/my_fonts/Mine',
          'Mine Button',
        ],
      ),
    );
    expect(report, hasNoDesignProblems);
  });
}
