// A number field shows its whole number, however narrow it is.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'lacquer_ui'),
    app: (child) => LacquerApp(home: child),
    fields: {
      'number field': (value, max) =>
          LacquerNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}
