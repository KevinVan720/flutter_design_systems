// The status bar's signs stand out from the page under them, whatever the phone's own mode, and a tap on an iPhone's
// leads the page to its top.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) =>
        PolariscopeApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const Column(
        children: [
          PolariscopeAppBar(title: Text('Today')),
          Expanded(child: SizedBox.expand()),
        ],
      ),
    },
  );
  testStatusBarTap(
    app: (brightness, home) =>
        PolariscopeApp(brightness: brightness, home: home),
    pages: {
      'a page': (context) => const Column(
        children: [
          PolariscopeAppBar(title: Text('Today')),
          Expanded(child: SingleChildScrollView(child: SizedBox(height: 2000))),
        ],
      ),
    },
  );
}
