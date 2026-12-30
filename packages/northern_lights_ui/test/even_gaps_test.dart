// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time and the strokes of a date.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'northern_lights_ui'),
    app: (child) => AuroraApp(home: child),
    breadcrumb: (words) => AuroraBreadcrumb(
      crumbs: [
        for (final word in words) AuroraCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'northern_lights_ui'),
    app: (child) => AuroraApp(home: child),
    textField: (words) => AuroraTextField(controller: words),
    times: {
      'time field': (hour, minute) => AuroraTimeField(
        value: AuroraTimeOfDay(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
    dates: {
      'date field': (day) => AuroraDateField(value: day, onChanged: (_) {}),
    },
  );
}
