// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb, the colon of a
// time.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'clay_ui'),
    app: (child) => ClayApp(home: child),
    breadcrumb: (words) => ClayBreadcrumb(
      crumbs: [
        for (final word in words)
          ClayCrumb(label: Text(word), onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'clay_ui'),
    app: (child) => ClayApp(home: child),
    textField: (words) => ClayTextField(controller: words),
    times: {
      'time field': (hour, minute) => ClayTimeField(
        value: ClayTime(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
  );
}
