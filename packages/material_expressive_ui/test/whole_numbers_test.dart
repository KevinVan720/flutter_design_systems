// A number field shows its whole number, however narrow it is.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'material_expressive_ui'),
    app: (child) => ExpressiveApp(home: child),
    fields: {
      'number field': (value, max) => ExpressiveNumberField(
        value: value.toInt(),
        min: 0,
        max: max.toInt(),
        onChanged: (_) {},
      ),
    },
  );
}
