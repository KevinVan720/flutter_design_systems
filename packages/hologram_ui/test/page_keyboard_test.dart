// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  HologramDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  HologramDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => HologramApp(home: home),
    page: (body) => HologramScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      showNavigation: false,
      body: body,
    ),
    overTabBar: (body) => HologramScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    field: const HologramTextField(labelText: 'Comment'),
  );
}
