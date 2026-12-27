// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => HyperApp(home: home),
    tooltip: (message, child) => HyperTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        HyperTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => HyperTooltip(
      message: name,
      child: HyperIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
