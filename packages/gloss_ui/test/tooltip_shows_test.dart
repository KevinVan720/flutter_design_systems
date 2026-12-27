// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => GlossApp(home: home),
    tooltip: (message, child) => GlossTooltip(message: message, child: child),
    richTooltip: (words, child) => GlossTooltip(
      richMessage: TextSpan(text: words),
      child: child,
    ),
    iconButton: (name) => GlossIconButton(
      icon: const SizedBox.square(dimension: 20),
      tooltip: name,
      onPressed: () {},
    ),
    iconButtonShowsName: true,
    menu: (name, item) => GlossMenu(
      items: [GlossMenuItem(label: Text(item), onPressed: () {})],
      builder: (context, toggle, open) => GlossIconButton(
        icon: const SizedBox.square(dimension: 20),
        tooltip: name,
        onPressed: toggle,
      ),
    ),
  );
}
