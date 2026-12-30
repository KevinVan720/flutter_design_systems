// The status bar's signs stand out from the page under them, whatever the phone's own mode, and a tap on an iPhone's
// leads the page to its top.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) =>
        NeumorphicApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const NeumorphicScaffold(
        topBar: NeumorphicAppBar(title: Text('Today')),
        body: SizedBox(height: 200),
      ),
    },
  );
  testStatusBarTap(
    app: (brightness, home) =>
        NeumorphicApp(brightness: brightness, home: home),
    pages: {
      'a page': (context) => const NeumorphicScaffold(
        topBar: NeumorphicAppBar(title: Text('Today')),
        body: SizedBox(height: 2000),
      ),
    },
  );
}
