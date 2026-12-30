// A number field shows its whole number, however narrow it is.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'ledger_ui'),
    app: (child) => LedgerApp(currency: 'USD', home: child),
    fields: {
      'stepper': (value, max) => LedgerStepper(
        value: value,
        min: 0,
        max: max,
        labelText: 'Guests',
        onChanged: (_) {},
      ),
    },
  );
}
