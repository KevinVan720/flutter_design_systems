// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  CivicNavigationDestination(
    icon: SizedBox.square(dimension: 20),
    label: 'Books',
  ),
  CivicNavigationDestination(
    icon: SizedBox.square(dimension: 20),
    label: 'Settings',
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => CivicApp(home: home),
    page: (body) => CivicScreen(scroll: false, body: body),
    overTabBar: (body) => CivicAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      child: CivicScreen(scroll: false, body: body),
    ),
    field: const CivicTextField(labelText: 'Comment'),
  );

  testSheetKeyboard(
    app: (home) => CivicApp(home: home),
    open: (context, builder) => showCivicBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const CivicTextField(labelText: 'Comment'),
  );
}
