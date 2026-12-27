// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    open: (context, rows) => LedgerActionSheet.show<String>(
      context,
      title: 'Move to',
      actions: [for (final row in rows) LedgerSheetAction(row, value: row)],
    ),
  );
}
