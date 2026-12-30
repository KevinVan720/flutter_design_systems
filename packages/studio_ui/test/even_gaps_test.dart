// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'studio_ui'),
    app: (child) => StudioApp(home: child),
    breadcrumb: (words) => StudioBreadcrumb(
      crumbs: [
        for (final word in words) StudioCrumb(Text(word), onPressed: () {}),
      ],
    ),
  );
}
