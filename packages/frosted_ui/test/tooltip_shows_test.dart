// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => FrostedApp(home: home),
    tooltip: (message, child) => FrostedTooltip(message: message, child: child),
    iconButton: (name) => FrostedTooltip(
      message: name,
      child: FrostedIconButton(
        const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
