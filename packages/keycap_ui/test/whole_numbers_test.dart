// A number field shows its whole number, however narrow it is.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'keycap_ui'),
    app: (child) => KeycapApp(home: child),
    fields: {
      'stepper': (value, max) =>
          KeycapStepper(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}
