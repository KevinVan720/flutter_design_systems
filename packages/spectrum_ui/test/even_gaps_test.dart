// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time and the strokes of a date.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  // Spectrum itself has 6.9 px before the arrow and 6 after it.
  testCrumbGaps(
    within: 1,
    loadFonts: () => loadFontManifest(package: 'spectrum_ui'),
    app: (child) => SpectrumApp(home: child),
    breadcrumb: (words) => SpectrumBreadcrumbs(
      crumbs: [
        for (final word in words) SpectrumCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'spectrum_ui'),
    app: (child) => SpectrumApp(home: child),
    times: {
      'time field': (hour, minute) => SpectrumTimeField(
        value: SpectrumTimeOfDay(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
    dates: {
      'date field': (day) => SpectrumDateField(value: day, onChanged: (_) {}),
    },
  );
}
