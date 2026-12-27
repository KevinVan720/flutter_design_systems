// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  BrutalDestination(icon: SizedBox.square(dimension: 20), label: Text('Books')),
  BrutalDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => BrutalApp(home: home),
    page: (body) => BrutalScreen(scroll: false, body: body),
    overTabBar: (body) => BrutalAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      child: BrutalScreen(scroll: false, body: body),
    ),
    field: const BrutalTextField(labelText: 'Comment'),
    footerPage: (body, footer) => BrutalScreen(footer: footer, body: body),
  );
}
