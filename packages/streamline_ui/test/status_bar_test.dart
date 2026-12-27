// The status bar's signs stand out from the page under them, whatever the phone's own mode.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) =>
        StreamlineApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const Column(
        children: [
          StreamlineAppBar(title: Text('Today')),
          Expanded(child: SizedBox.expand()),
        ],
      ),
    },
  );
}
