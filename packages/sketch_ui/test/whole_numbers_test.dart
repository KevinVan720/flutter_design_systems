// A number field shows its whole number, however narrow it is.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'sketch_ui'),
    app: (child) => SketchApp(home: child),
    fields: {
      'number field': (value, max) =>
          SketchNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}
