// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => TermApp(home: home),
    tooltip: (message, child) => TermTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        TermTooltip(message: 'Timer', content: Text(words), child: child),
    iconButton: (name) => TermTooltip(
      message: name,
      child: TermIconButton(
        glyph: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
