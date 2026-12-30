// A number field shows its whole number, however narrow it is.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'pixel_art_ui'),
    app: (child) => PixelApp(home: child),
    fields: {
      'number field': (value, max) =>
          PixelNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}
