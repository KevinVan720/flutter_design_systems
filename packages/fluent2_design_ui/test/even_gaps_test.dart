// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'fluent2_design_ui'),
    app: (child) => Fluent2App(home: child),
    breadcrumb: (words) => Fluent2Breadcrumb(
      items: [
        for (final word in words) Fluent2BreadcrumbItem(word, onPressed: () {}),
      ],
    ),
  );
}
