// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => PolariscopeApp(home: home),
    tooltip: (message, child) =>
        PolariscopeTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        PolariscopeTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => PolariscopeTooltip(
      message: name,
      child: PolariscopeIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
