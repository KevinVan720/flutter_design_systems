// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => PixelApp(home: home),
    tooltip: (message, child) => PixelTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        PixelTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => PixelTooltip(
      message: name,
      child: PixelIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
