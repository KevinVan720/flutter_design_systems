// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  PolariscopeDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  PolariscopeDestination(
    icon: SizedBox.square(dimension: 20),
    label: 'Settings',
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => PolariscopeApp(home: home),
    page: (body) => PolariscopeScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      showNavigation: false,
      body: body,
    ),
    overTabBar: (body) => PolariscopeScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    field: const PolariscopeTextField(label: 'Comment'),
  );
}
