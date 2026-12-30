// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time and the strokes of a date.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'streamline_ui'),
    app: (child) => StreamlineApp(home: child),
    breadcrumb: (words) => StreamlineBreadcrumb(
      crumbs: [
        for (final word in words)
          StreamlineCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'streamline_ui'),
    app: (child) => StreamlineApp(home: child),
    textField: (words) => StreamlineTextField(controller: words),
    times: {
      'time field': (hour, minute) => StreamlineTimeField(
        value: StreamlineTimeOfDay(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
    dates: {
      'date field': (day) => StreamlineDateField(value: day, onChanged: (_) {}),
    },
  );
}
