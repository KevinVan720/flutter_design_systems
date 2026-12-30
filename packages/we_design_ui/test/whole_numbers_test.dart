// A number field shows its whole number, however narrow it is.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'we_design_ui'),
    app: (child) => WeApp(home: child),
    fields: {
      'number field': (value, max) =>
          WeNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}
