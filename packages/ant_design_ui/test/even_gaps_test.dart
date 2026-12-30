// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'ant_design_ui'),
    app: (child) => AntApp(home: child),
    breadcrumb: (words) => AntBreadcrumb(
      items: [
        for (final word in words)
          AntBreadcrumbItem(label: word, onPressed: () {}),
      ],
    ),
  );
}
