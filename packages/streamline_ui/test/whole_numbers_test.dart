// A number field shows its whole number, however narrow it is.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'streamline_ui'),
    app: (child) => StreamlineApp(home: child),
    fields: {
      'number field': (value, max) => StreamlineNumberField(
        value: value,
        min: 0,
        max: max,
        onChanged: (_) {},
      ),
    },
  );
}
