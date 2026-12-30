// A number field shows its whole number, however narrow it is.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:ui_core_test/whole_numbers.dart';

void main() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'comic_ui'),
    app: (child) => ComicApp(home: child),
    fields: {
      'number field': (value, max) => ComicNumberField(
        value: value.toInt(),
        min: 0,
        max: max.toInt(),
        onChanged: (_) {},
      ),
    },
  );
}
