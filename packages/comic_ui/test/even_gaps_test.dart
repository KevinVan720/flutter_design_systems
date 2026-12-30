// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/even_gaps.dart';

void main() {
  testCrumbGaps(
    loadFonts: comicLoadFonts,
    app: (child) => ComicApp(home: child),
    breadcrumb: (words) => ComicBreadcrumb([
      for (final word in words) ComicCrumb(word, onPressed: () {}),
    ]),
  );
}
