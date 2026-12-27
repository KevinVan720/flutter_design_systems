// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => AuroraApp(home: home),
    tooltip: (message, child) => AuroraTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        AuroraTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => AuroraTooltip(
      message: name,
      child: AuroraIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
