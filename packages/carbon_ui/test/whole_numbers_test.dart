// A number field shows its whole number, however narrow it is.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'carbon_ui'),
    app: (child) => CarbonApp(home: child),
    fields: {
      'number field': (value, max) =>
          CarbonNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}
