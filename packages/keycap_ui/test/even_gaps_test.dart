// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'keycap_ui'),
    app: (child) => KeycapApp(home: child),
    breadcrumb: (words) => KeycapBreadcrumb(
      crumbs: [
        for (final word in words) KeycapCrumb(Text(word), onPressed: () {}),
      ],
    ),
  );
}
