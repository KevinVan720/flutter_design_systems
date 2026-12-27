// The status bar's signs stand out from the page under them, whatever the phone's own mode.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) => SpectrumApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const Column(
        children: [
          SpectrumAppBar(title: Text('Today')),
          Expanded(child: SizedBox.expand()),
        ],
      ),
    },
  );
}
