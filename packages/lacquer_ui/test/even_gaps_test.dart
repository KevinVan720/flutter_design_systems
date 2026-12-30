// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'lacquer_ui'),
    app: (child) => LacquerApp(home: child),
    breadcrumb: (words) => LacquerBreadcrumb(
      crumbs: [
        for (final word in words)
          LacquerCrumb(label: Text(word), onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'lacquer_ui'),
    app: (child) => LacquerApp(home: child),
    textField: (words) => LacquerTextField(controller: words),
    times: {
      'time field': (hour, minute) => LacquerTimeField(
        value: LacquerTime(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
  );
}
