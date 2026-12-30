// A number field shows its whole number, however narrow it is.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'retro_desktop_ui'),
    app: (child) => RetroDesktopApp(home: child),
    fields: {
      'number field': (value, max) => RetroDesktopNumberField(
        value: value.toInt(),
        min: 0,
        max: max.toInt(),
        onChanged: (_) {},
      ),
    },
  );
}
