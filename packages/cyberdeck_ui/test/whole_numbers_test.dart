// A number field shows its whole number, however narrow it is.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'cyberdeck_ui'),
    app: (child) => CyberdeckApp(home: child),
    fields: {
      'number field': (value, max) => CyberdeckNumberField(
        value: value,
        min: 0,
        max: max,
        onChanged: (_) {},
      ),
    },
  );
}
