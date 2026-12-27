// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => Fluent2App(home: home),
    tooltip: (message, child) => Fluent2Tooltip(message: message, child: child),
    iconButton: (name) => Fluent2Tooltip(
      message: name,
      child: Fluent2IconButton(
        const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
