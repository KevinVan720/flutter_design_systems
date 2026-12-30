// A number field shows its whole number, however narrow it is.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'clay_ui'),
    app: (child) => ClayApp(home: child),
    fields: {
      'number field': (value, max) =>
          ClayNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}
