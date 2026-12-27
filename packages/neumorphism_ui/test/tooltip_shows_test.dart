// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => NeumorphicApp(home: home),
    tooltip: (message, child) =>
        NeumorphicTooltip(message: message, child: child),
    iconButton: (name) => NeumorphicTooltip(
      message: name,
      child: NeumorphicIconButton(
        const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
