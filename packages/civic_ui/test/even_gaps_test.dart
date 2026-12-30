// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'civic_ui'),
    app: (child) => CivicApp(home: child),
    breadcrumb: (words) => CivicBreadcrumbs(
      items: [
        for (final word in words)
          CivicBreadcrumb(
            label: word,
            onPressed: word == words.last ? null : () {},
          ),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'civic_ui'),
    app: (child) => CivicApp(home: child),
    textField: (words) => CivicTextField(controller: words),
    times: {
      'time input': (hour, minute) => CivicTimeInput(
        value: RawTimeOfDay(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
  );
}
