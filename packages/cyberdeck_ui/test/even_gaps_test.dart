// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'cyberdeck_ui'),
    app: (child) => CyberdeckApp(home: child),
    breadcrumb: (words) => CyberdeckBreadcrumb(
      items: [
        for (final word in words)
          CyberdeckBreadcrumbItem(label: Text(word), onPressed: () {}),
      ],
    ),
  );
}
