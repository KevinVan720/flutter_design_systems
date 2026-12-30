// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/even_gaps.dart';

void main() {
  // Each slash is drawn by hand, a little higher or lower than the last.
  testCrumbGaps(
    within: .7,
    loadFonts: sketchLoadFonts,
    app: (child) => SketchApp(home: child),
    breadcrumb: (words) => SketchBreadcrumb(
      crumbs: [
        for (final word in words) SketchCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: sketchLoadFonts,
    app: (child) => SketchApp(home: child),
    textField: (words) => SketchTextField(controller: words),
    times: {
      'time field': (hour, minute) => SketchTimeField(
        value: SketchTime(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
  );
}
