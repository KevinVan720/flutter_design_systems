// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => HologramApp(home: home),
    tooltip: (message, child) =>
        HologramTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        HologramTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => HologramTooltip(
      message: name,
      child: HologramIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
