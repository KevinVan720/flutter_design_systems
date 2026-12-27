// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  ClayDestination(icon: SizedBox.square(dimension: 20), label: Text('Books')),
  ClayDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => ClayApp(home: home),
    page: (body) => ClayScreen(scroll: false, body: body),
    overTabBar: (body) => ClayScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: ClayScreen(scroll: false, body: body),
    ),
    field: const ClayTextField(labelText: 'Comment'),
    footerPage: (body, footer) => ClayScreen(footer: footer, body: body),
  );
}
