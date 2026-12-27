// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  LedgerNavItem(SizedBox.square(dimension: 20), 'Books'),
  LedgerNavItem(SizedBox.square(dimension: 20), 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    page: (body) => LedgerScreen(scrollable: false, body: body),
    overTabBar: (body) => LedgerAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: LedgerScreen(scrollable: false, body: body),
    ),
    field: const LedgerTextField(labelText: 'Comment'),
    footerPage: (body, footer) => LedgerScreen(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    open: (context, builder) => LedgerSheet.show<void>(
      context,
      title: 'New task',
      builder: (context) => [builder(context)],
    ),
    field: const LedgerTextField(labelText: 'Comment'),
  );
}
