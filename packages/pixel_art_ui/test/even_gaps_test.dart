// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'pixel_art_ui'),
    app: (child) => PixelApp(home: child),
    breadcrumb: (words) => PixelBreadcrumb(
      crumbs: [
        for (final word in words) PixelCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'pixel_art_ui'),
    app: (child) => PixelApp(home: child),
    textField: (words) => PixelTextField(controller: words),
    times: {
      'time field': (hour, minute) => PixelTimeField(
        value: PixelTime(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
  );
}
