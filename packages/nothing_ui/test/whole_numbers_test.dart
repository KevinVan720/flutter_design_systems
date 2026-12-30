// A number field shows its whole number, however narrow it is.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'nothing_ui'),
    app: (child) => NothingApp(home: child),
    fields: {
      'number field': (value, max) =>
          NothingNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}
