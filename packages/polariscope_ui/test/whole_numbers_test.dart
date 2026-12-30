// A number field shows its whole number, however narrow it is.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'polariscope_ui'),
    app: (child) => PolariscopeApp(home: child),
    fields: {
      'number field': (value, max) => PolariscopeNumberField(
        value: value,
        min: 0,
        max: max,
        onChanged: (_) {},
      ),
    },
  );
}
