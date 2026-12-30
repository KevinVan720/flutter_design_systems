// A number field shows its whole number, however narrow it is.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'spectrum_ui'),
    app: (child) => SpectrumApp(home: child),
    fields: {
      'number field': (value, max) => SpectrumNumberField(
        value: value,
        min: 0,
        max: max,
        onChanged: (_) {},
      ),
    },
  );
}
