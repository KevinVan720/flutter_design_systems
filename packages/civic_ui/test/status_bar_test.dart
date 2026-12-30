// The status bar's signs stand out from the page under them, whatever the phone's own mode, and a tap on an iPhone's
// leads the page to its top.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) => CivicApp(brightness: brightness, home: home),
    pages: {
      'a scaffold with a top bar': (context) => const CivicScaffold(
        topBar: CivicTopBar(title: Text('Today')),
        body: SizedBox.expand(),
      ),
      'a page with a top bar': (context) => const CivicScreen(
        topBar: CivicTopBar(title: Text('Today')),
        body: SizedBox(height: 200),
      ),
    },
  );
  testStatusBarTap(
    app: (brightness, home) => CivicApp(brightness: brightness, home: home),
    pages: {
      'a page': (context) => const CivicScaffold(
        topBar: CivicTopBar(title: Text('Today')),
        body: SingleChildScrollView(child: SizedBox(height: 2000)),
      ),
    },
  );
}
