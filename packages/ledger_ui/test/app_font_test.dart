// An app's own font families inside Ledger: each reaches the text as the app names it, not behind Ledger's package.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets("an app's own families keep their names", (tester) async {
    final typed = TextEditingController(text: 'Rye');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      LedgerApp(
        currency: 'EUR',
        theme: LedgerThemeData.light().copyWith(
          components: LedgerComponentThemes(
            button: LedgerStyle.from(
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
            LedgerButton(
              const Text('Bake'),
              onPressed: () {},
              style: LedgerStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Button'),
              ),
            ),
            LedgerButton(const Text('Cool'), onPressed: () {}),
            LedgerTextField(
              labelText: 'Loaf',
              controller: typed,
              style: LedgerStyle.from(
                textStyle: const TextStyle(fontFamily: 'Mine Field'),
              ),
            ),
          ],
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(
        label: 'Ledger',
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
