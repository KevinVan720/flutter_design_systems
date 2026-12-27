// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => StudioApp(home: home),
    tooltip: (message, child) => StudioTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        StudioTooltip(message: 'Timer', content: Text(words), child: child),
    iconButton: (name) => StudioIconButton(
      icon: const SizedBox.square(dimension: 20),
      tooltip: name,
      onPressed: () {},
    ),
    iconButtonShowsName: true,
    menu: (name, item) => StudioMenu(
      items: [StudioMenuItem(label: Text(item), onPressed: () {})],
      builder: (context, toggle, open) => StudioIconButton(
        icon: const SizedBox.square(dimension: 20),
        tooltip: name,
        onPressed: toggle,
      ),
    ),
  );
}
