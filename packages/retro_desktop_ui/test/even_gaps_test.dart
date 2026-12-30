// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'retro_desktop_ui'),
    app: (child) => RetroDesktopApp(home: child),
    breadcrumb: (words) => RetroDesktopBreadcrumb(
      items: [
        for (final word in words)
          RetroDesktopBreadcrumbItem(word, onPressed: () {}),
      ],
    ),
  );
}
