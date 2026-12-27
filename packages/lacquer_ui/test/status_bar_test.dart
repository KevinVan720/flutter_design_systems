// The status bar's signs stand out from the page under them, whatever the phone's own mode.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) => LacquerApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const LacquerScreen(
        topBar: LacquerAppBar(title: Text('Today')),
        body: SizedBox(height: 200),
      ),
    },
  );
}
