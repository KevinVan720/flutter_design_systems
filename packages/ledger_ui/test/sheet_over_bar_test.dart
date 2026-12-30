// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  LedgerNavItem(SizedBox.square(dimension: 20), 'Books'),
  LedgerNavItem(SizedBox.square(dimension: 20), 'Settings'),
];

void main() {
  testSheetOverBar(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    overBar: (body) => LedgerAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: LedgerScreen(scrollable: false, body: body),
    ),
    open: (context, builder) => LedgerSheet.show<void>(
      context,
      title: 'New task',
      builder: (context) => [builder(context)],
    ),
    openActions: (context, rows) => LedgerActionSheet.show<String>(
      context,
      title: 'Move to',
      actions: [for (final row in rows) LedgerSheetAction(row, value: row)],
    ),
  );
}
