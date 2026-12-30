// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time and the strokes of a date.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'polariscope_ui'),
    app: (child) => PolariscopeApp(home: child),
    breadcrumb: (words) => PolariscopeBreadcrumb(
      crumbs: [
        for (final word in words)
          PolariscopeCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'polariscope_ui'),
    app: (child) => PolariscopeApp(home: child),
    textField: (words) => PolariscopeTextField(controller: words),
    times: {
      'time field': (hour, minute) => PolariscopeTimeField(
        value: PolariscopeTimeOfDay(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
    dates: {
      'date field': (day) =>
          PolariscopeDateField(value: day, onChanged: (_) {}),
    },
  );
}
