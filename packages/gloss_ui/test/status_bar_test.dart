// The status bar's signs stand out from the page under them, whatever the phone's own mode.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) => GlossApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const GlossScreen(
        topBar: GlossTopBar(title: Text('Today')),
        body: SizedBox(height: 200),
      ),
    },
  );
}
