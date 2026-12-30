// A number field shows its whole number, however narrow it is.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'northern_lights_ui'),
    app: (child) => AuroraApp(home: child),
    fields: {
      'number field': (value, max) =>
          AuroraNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}
