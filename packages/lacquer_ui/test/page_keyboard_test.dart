// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  LacquerDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Books'),
  ),
  LacquerDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => LacquerApp(home: home),
    page: (body) => LacquerScreen(scroll: false, body: body),
    overTabBar: (body) => LacquerScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: LacquerScreen(scroll: false, body: body),
    ),
    field: const LacquerTextField(labelText: 'Comment'),
    footerPage: (body, footer) => LacquerScreen(footer: footer, body: body),
  );
}
