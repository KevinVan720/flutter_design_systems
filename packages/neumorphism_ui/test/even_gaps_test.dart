// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'neumorphism_ui'),
    app: (child) => NeumorphicApp(home: child),
    breadcrumb: (words) => NeumorphicBreadcrumb(
      crumbs: [
        for (final word in words)
          NeumorphicCrumb(label: Text(word), onPressed: () {}),
      ],
    ),
  );
}
