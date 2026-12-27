// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => BrutalApp(home: home),
    tooltip: (message, child) => BrutalTooltip(message: message, child: child),
    iconButton: (name) => BrutalTooltip(
      message: name,
      child: BrutalIconButton(
        icon: const SizedBox.square(dimension: 20),
        tooltip: name,
        onPressed: () {},
      ),
    ),
  );
}
