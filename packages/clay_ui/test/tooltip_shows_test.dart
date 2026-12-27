// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => ClayApp(home: home),
    tooltip: (message, child) => ClayTooltip(message: message, child: child),
    iconButton: (name) => ClayIconButton(
      icon: const SizedBox.square(dimension: 20),
      tooltip: name,
      onPressed: () {},
    ),
    iconButtonShowsName: true,
    menu: (name, item) => ClayMenu(
      items: [ClayMenuItem(label: Text(item), onPressed: () {})],
      builder: (context, toggle, open) => ClayIconButton(
        icon: const SizedBox.square(dimension: 20),
        tooltip: name,
        onPressed: toggle,
      ),
    ),
  );
}
