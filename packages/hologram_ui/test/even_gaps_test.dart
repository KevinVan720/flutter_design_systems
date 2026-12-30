// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'hologram_ui'),
    app: (child) => HologramApp(home: child),
    breadcrumb: (words) => HologramBreadcrumb(
      crumbs: [
        for (final word in words) HologramCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'hologram_ui'),
    app: (child) => HologramApp(home: child),
    textField: (words) => HologramTextField(controller: words),
    times: {
      'time field': (hour, minute) => HologramTimeField(
        value: HologramTime(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
  );
}
