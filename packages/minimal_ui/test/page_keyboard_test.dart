// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  MinimalNavItem(SizedBox.square(dimension: 20), 'Books'),
  MinimalNavItem(SizedBox.square(dimension: 20), 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => MinimalApp(home: home),
    page: (body) => MinimalScaffold(scroll: false, body: body),
    overTabBar: (body) => MinimalAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: MinimalScaffold(scroll: false, body: body),
    ),
    field: const MinimalTextField(labelText: 'Comment'),
    footerPage: (body, footer) => MinimalScaffold(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => MinimalApp(home: home),
    open: (context, builder) => showMinimalBottomSheet<void>(
      context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const MinimalTextField(labelText: 'Comment'),
  );
}
