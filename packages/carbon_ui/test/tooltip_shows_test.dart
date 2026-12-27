// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => CarbonApp(home: home),
    tooltip: (message, child) => CarbonTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        CarbonTooltip(message: 'Timer', content: Text(words), child: child),
    iconButton: (name) => CarbonTooltip(
      message: name,
      child: CarbonIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
