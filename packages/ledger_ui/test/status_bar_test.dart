// The status bar's signs stand out from the page under them, whatever the phone's own mode, and a tap on an iPhone's
// leads the page to its top.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) =>
        LedgerApp(currency: 'USD', brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const LedgerScreen(
        topBar: LedgerTopBar(title: Text('Today')),
        body: SizedBox(height: 200),
      ),
    },
  );
  testStatusBarTap(
    app: (brightness, home) =>
        LedgerApp(currency: 'USD', brightness: brightness, home: home),
    pages: {
      'a page': (context) => const LedgerScreen(
        topBar: LedgerTopBar(title: Text('Today')),
        body: SizedBox(height: 2000),
      ),
    },
  );
}
