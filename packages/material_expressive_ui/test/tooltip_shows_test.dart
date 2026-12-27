// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => ExpressiveApp(home: home),
    tooltip: (message, child) =>
        ExpressiveTooltip.plain(message: Text(message), child: child),
    richTooltip: (words, child) =>
        ExpressiveTooltip.rich(text: Text(words), child: child),
    iconButton: (name) => ExpressiveTooltip.plain(
      message: Text(name),
      child: ExpressiveIconButton(
        const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
