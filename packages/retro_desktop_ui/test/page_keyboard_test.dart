// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  RetroDesktopNavItem(
    label: 'Books',
    short: 'Books',
    icon: SizedBox.square(dimension: 20),
  ),
  RetroDesktopNavItem(
    label: 'Settings',
    short: 'Settings',
    icon: SizedBox.square(dimension: 20),
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => RetroDesktopApp(home: home),
    page: (body) => RetroDesktopScaffold(scroll: false, body: body),
    overTabBar: (body) => RetroDesktopAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: RetroDesktopScaffold(scroll: false, body: body),
    ),
    field: const RetroDesktopTextField(labelText: 'Comment'),
    footerPage: (body, footer) =>
        RetroDesktopScaffold(footer: footer, body: body),
  );
}
