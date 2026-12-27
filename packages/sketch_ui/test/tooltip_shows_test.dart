// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => SketchApp(home: home),
    tooltip: (message, child) => SketchTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        SketchTooltip(message: 'Timer', content: Text(words), child: child),
    iconButton: (name) => SketchTooltip(
      message: name,
      child: SketchIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
