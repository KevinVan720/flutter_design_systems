// A number field shows its whole number, however narrow it is.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'gloss_ui'),
    app: (child) => GlossApp(home: child),
    fields: {
      'stepper': (value, max) => GlossStepper(
        value: value.toInt(),
        min: 0,
        max: max.toInt(),
        onChanged: (_) {},
      ),
    },
  );
}
