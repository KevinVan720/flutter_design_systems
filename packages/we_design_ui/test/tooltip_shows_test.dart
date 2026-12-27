// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => WeApp(home: home),
    tooltip: (message, child) => WeTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        WeTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => WeTooltip(
      message: name,
      child: WeIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
