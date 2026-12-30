// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'brutal_ui'),
    app: (child) => BrutalApp(home: child),
    breadcrumb: (words) => BrutalBreadcrumb(
      crumbs: [
        for (final word in words) BrutalCrumb(Text(word), onPressed: () {}),
      ],
    ),
  );
}
