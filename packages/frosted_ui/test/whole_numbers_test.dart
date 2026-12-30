// A number field shows its whole number, however narrow it is.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'frosted_ui'),
    app: (child) => FrostedApp(home: child),
    fields: {
      'number field': (value, max) => FrostedNumberField(
        value: value.toInt(),
        min: 0,
        max: max.toInt(),
        labelText: 'Guests',
        onChanged: (_) {},
      ),
    },
  );
}
