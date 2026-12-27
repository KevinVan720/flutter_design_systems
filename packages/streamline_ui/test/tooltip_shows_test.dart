// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => StreamlineApp(home: home),
    tooltip: (message, child) =>
        StreamlineTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        StreamlineTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => StreamlineTooltip(
      message: name,
      child: StreamlineIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
