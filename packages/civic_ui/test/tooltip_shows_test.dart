// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => CivicApp(home: home),
    tooltip: (message, child) => CivicTooltip(message: message, child: child),
    iconButton: (name) => CivicTooltip(
      message: name,
      child: CivicIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
