// A number field shows its whole number, however narrow it is.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'studio_ui'),
    app: (child) => StudioApp(home: child),
    fields: {
      'stepper': (value, max) => StudioStepper(
        value: value.toInt(),
        min: 0,
        max: max.toInt(),
        onChanged: (_) {},
      ),
    },
  );
}
