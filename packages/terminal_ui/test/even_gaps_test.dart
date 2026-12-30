// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'terminal_ui'),
    app: (child) => TermApp(home: child),
    breadcrumb: (words) => TermBreadcrumb(
      crumbs: [for (final word in words) (label: word, onPressed: () {})],
    ),
  );
}
