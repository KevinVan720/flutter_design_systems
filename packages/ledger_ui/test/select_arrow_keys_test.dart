// The arrow keys go on from a select's value, however its list was opened.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => LedgerApp(currency: 'USD', home: home),
  select: (options, value, onChanged) => LedgerSelect<String>(
    items: [for (final o in options) LedgerSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
