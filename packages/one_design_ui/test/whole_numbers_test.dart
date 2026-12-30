// A number field shows its whole number, however narrow it is.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'one_design_ui'),
    app: (child) => OneApp(home: child),
    fields: {
      'number field': (value, max) =>
          OneNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}
