// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => BacklitApp(home: home),
    tooltip: (message, child) => BacklitTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        BacklitTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => BacklitTooltip(
      message: name,
      child: BacklitIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
