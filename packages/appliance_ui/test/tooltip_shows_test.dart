// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => ApplianceApp(home: home),
    tooltip: (message, child) =>
        ApplianceTooltip(message: message, child: child),
    iconButton: (name) => ApplianceTooltip(
      message: name,
      child: ApplianceIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
