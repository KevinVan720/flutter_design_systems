// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => RetroDesktopApp(home: home),
    tooltip: (message, child) =>
        RetroDesktopTooltip(message: message, child: child),
    richTooltip: (words, child) => RetroDesktopTooltip(
      message: 'Timer',
      content: Text(words),
      child: child,
    ),
    iconButton: (name) => RetroDesktopTooltip(
      message: name,
      child: RetroDesktopIconButton(
        const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
