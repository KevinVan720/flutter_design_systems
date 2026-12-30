// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time and the strokes of a date.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'one_design_ui'),
    app: (child) => OneApp(home: child),
    breadcrumb: (words) => OneBreadcrumb(
      crumbs: [
        for (final word in words) OneCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'one_design_ui'),
    app: (child) => OneApp(home: child),
    textField: (words) => OneTextField(controller: words),
    times: {
      'time field': (hour, minute) => OneTimeField(
        value: OneTimeOfDay(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
    dates: {'date field': (day) => OneDateField(value: day, onChanged: (_) {})},
  );
}
