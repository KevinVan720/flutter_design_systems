// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => NothingApp(home: home),
    tooltip: (message, child) => NothingTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        NothingTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => NothingTooltip(
      message: name,
      child: NothingIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
