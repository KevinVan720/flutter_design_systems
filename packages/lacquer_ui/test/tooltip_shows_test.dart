// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => LacquerApp(home: home),
    tooltip: (message, child) => LacquerTooltip(message: message, child: child),
    richTooltip: (words, child) => LacquerTooltip(
      richMessage: TextSpan(text: words),
      child: child,
    ),
    iconButton: (name) => LacquerTooltip(
      message: name,
      child: LacquerIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
