// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => ComicApp(home: home),
    tooltip: (message, child) => ComicTooltip(message: message, child: child),
    iconButton: (name) => ComicTooltip(
      message: name,
      child: ComicIconButton(
        const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
