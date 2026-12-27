// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => CyberdeckApp(home: home),
    tooltip: (message, child) =>
        CyberdeckTooltip(message: message, child: child),
    richTooltip: (words, child) => CyberdeckTooltip(
      richMessage: TextSpan(text: words),
      child: child,
    ),
    iconButton: (name) => CyberdeckTooltip(
      message: name,
      child: CyberdeckIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
