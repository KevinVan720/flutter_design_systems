// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without. A long
// bottom sheet ends under the status bar.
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

  testSheetKeyboard(
    app: (home) => RetroDesktopApp(home: home),
    open: (context, builder) => showRetroDesktopBottomSheet<void>(
      context,
      builder: (context) => RetroDesktopBottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    field: const RetroDesktopTextField(labelText: 'Comment'),
  );
}
