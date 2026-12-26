// The status bar's signs stand out from the page under them, whatever the phone's own mode.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) => KeycapApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const KeycapScreen(
        topBar: KeycapAppBar(title: Text('Today')),
        body: SizedBox(height: 200),
      ),
    },
  );
}
