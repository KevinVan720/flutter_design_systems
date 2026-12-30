// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time and the strokes of a date.
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;
import 'package:we_design_ui/we_design_ui.dart';

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'we_design_ui'),
    app: (child) => WeApp(home: child),
    breadcrumb: (words) => WeBreadcrumb(
      crumbs: [
        for (final word in words) WeCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'we_design_ui'),
    app: (child) => WeApp(home: child),
    textField: (words) => WeTextField(controller: words),
    times: {
      'time field': (hour, minute) => WeTimeField(
        value: WeTimeOfDay(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
    dates: {'date field': (day) => WeDateField(value: day, onChanged: (_) {})},
  );
}
