// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time and the strokes of a date.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'nothing_ui'),
    app: (child) => NothingApp(home: child),
    breadcrumb: (words) => NothingBreadcrumb(
      crumbs: [
        for (final word in words) NothingCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'nothing_ui'),
    app: (child) => NothingApp(home: child),
    textField: (words) => NothingTextField(controller: words),
    times: {
      'time field': (hour, minute) => NothingTimeField(
        value: NothingTimeOfDay(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
    dates: {
      'date field': (day) => NothingDateField(value: day, onChanged: (_) {}),
    },
  );
}
