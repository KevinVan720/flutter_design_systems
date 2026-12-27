// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  TermNavigationDestination(label: Text('Books')),
  TermNavigationDestination(label: Text('Settings')),
];

void main() {
  testPageKeyboard(
    app: (home) => TermApp(home: home),
    page: (body) => TermScaffold(body: body),
    overTabBar: (body) => TermScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    field: const TermTextField(labelText: 'Comment'),
  );

  testSheetKeyboard(
    app: (home) => TermApp(home: home),
    open: (context, builder) => showTermSheet<void>(
      context: context,
      builder: (context) =>
          TermSheet(title: const Text('New task'), child: builder(context)),
    ),
    field: const TermTextField(labelText: 'Comment'),
  );
}
