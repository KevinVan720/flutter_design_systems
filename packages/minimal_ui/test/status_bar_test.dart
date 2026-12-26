// The status bar's signs stand out from the page under them, whatever the phone's own mode.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) => MinimalApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const MinimalScaffold(
        topBar: MinimalAppBar(title: 'Today'),
        body: SizedBox(height: 200),
      ),
    },
  );
}
