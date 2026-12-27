// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => MinimalApp(home: home),
    tooltip: (message, child) => MinimalTooltip(message: message, child: child),
    iconButton: (name) => MinimalTooltip(
      message: name,
      child: MinimalIconButton(
        const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
