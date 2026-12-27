// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => OneApp(home: home),
    tooltip: (message, child) => OneTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        OneTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => OneTooltip(
      message: name,
      child: OneIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
