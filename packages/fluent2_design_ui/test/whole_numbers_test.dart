// A number field shows its whole number, however narrow it is.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'fluent2_design_ui'),
    app: (child) => Fluent2App(home: child),
    fields: {
      'number field': (value, max) =>
          Fluent2SpinButton(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}
