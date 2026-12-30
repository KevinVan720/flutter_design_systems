// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'carbon_ui'),
    app: (child) => CarbonApp(home: child),
    breadcrumb: (words) => CarbonBreadcrumb(
      crumbs: [
        for (final word in words)
          CarbonCrumb(
            label: word,
            onPressed: word == words.last ? null : () {},
          ),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'carbon_ui'),
    app: (child) => CarbonApp(home: child),
    textField: (words) => CarbonTextField(controller: words),
    times: {
      'time field': (hour, minute) => CarbonTimeField(
        value: CarbonTime(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
  );
}
