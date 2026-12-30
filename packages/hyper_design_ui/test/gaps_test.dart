// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time and the strokes of a date.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'hyper_design_ui'),
    app: (child) => HyperApp(home: child),
    breadcrumb: (words) => HyperBreadcrumb(
      crumbs: [
        for (final word in words) HyperCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'hyper_design_ui'),
    app: (child) => HyperApp(home: child),
    textField: (words) => HyperTextField(controller: words),
    times: {
      'time field': (hour, minute) => HyperTimeField(
        value: HyperTimeOfDay(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
    dates: {
      'date field': (day) => HyperDateField(value: day, onChanged: (_) {}),
    },
  );
}
