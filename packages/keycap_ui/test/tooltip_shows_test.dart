// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => KeycapApp(home: home),
    tooltip: (message, child) => KeycapTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        KeycapTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => KeycapTooltip(
      message: name,
      child: KeycapIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
