// What stands between two words of one line is in the middle of its gap: the arrows of a breadcrumb.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'ledger_ui'),
    app: (child) => LedgerApp(currency: 'USD', home: child),
    breadcrumb: (words) => LedgerBreadcrumb([
      for (final word in words) LedgerCrumb(word, onTap: () {}),
    ]),
  );
}
