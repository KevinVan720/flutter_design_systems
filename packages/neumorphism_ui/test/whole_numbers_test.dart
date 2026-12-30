// A number field shows its whole number, however narrow it is.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'neumorphism_ui'),
    app: (child) => NeumorphicApp(home: child),
    fields: {
      'number field': (value, max) => NeumorphicNumberField(
        value: value,
        min: 0,
        max: max,
        onChanged: (_) {},
      ),
    },
  );
}
