// The status bar's signs stand out from the page under them, whatever the phone's own mode.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) => PixelApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const Column(
        children: [
          PixelAppBar(title: Text('Today')),
          Expanded(child: SizedBox.expand()),
        ],
      ),
    },
  );
}
