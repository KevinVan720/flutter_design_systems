// A number field shows its whole number, however narrow it is.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'hologram_ui'),
    app: (child) => HologramApp(home: child),
    fields: {
      'number field': (value, max) => HologramNumberField(
        value: value,
        min: 0,
        max: max,
        onChanged: (_) {},
      ),
    },
  );
}
