// The status bar's signs stand out from the page under them, whatever the phone's own mode.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) => ComicApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const ComicScaffold(
        topBar: ComicAppBar(title: Text('Today')),
        body: SizedBox(height: 200),
      ),
    },
  );
}
