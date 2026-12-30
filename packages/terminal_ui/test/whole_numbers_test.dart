// A number field shows its whole number, however narrow it is.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'terminal_ui'),
    app: (child) => TermApp(home: child),
    fields: {
      'number field': (value, max) => TermNumberField(
        value: value.toInt(),
        min: 0,
        max: max.toInt(),
        semanticLabel: 'guests',
        onChanged: (_) {},
      ),
    },
  );
}
