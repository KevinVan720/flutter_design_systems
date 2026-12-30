// The status bar's signs stand out from the page under them, whatever the phone's own mode, and a tap on an iPhone's
// leads the page to its top.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) =>
        RetroDesktopApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const RetroDesktopScaffold(
        appBar: RetroDesktopAppBar(title: Text('Today')),
        body: SizedBox(height: 200),
      ),
      'a page under a menu bar': (context) => RetroDesktopScaffold(
        appBar: RetroDesktopMenuBar(
          menus: [
            RawMenuEntry(
              label: 'File',
              children: [RawMenuEntry(label: 'New', onPressed: () {})],
            ),
          ],
        ),
        body: const SizedBox(height: 200),
      ),
    },
  );
  testStatusBarTap(
    app: (brightness, home) =>
        RetroDesktopApp(brightness: brightness, home: home),
    pages: {
      'a page': (context) => const RetroDesktopScaffold(
        appBar: RetroDesktopAppBar(title: Text('Today')),
        body: SizedBox(height: 2000),
      ),
    },
  );
}
