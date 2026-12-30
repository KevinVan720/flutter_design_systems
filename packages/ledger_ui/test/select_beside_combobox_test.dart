// A combobox's open list marks its value, the pointer's row and the keys' as a select's does.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) =>
        LedgerApp(currency: 'USD', brightness: brightness, home: home),
    select: (options, value) => LedgerSelect<String>(
      items: [for (final o in options) LedgerSelectItem(value: o, label: o)],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => LedgerCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => LedgerMultiSelect<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
    palette: (context, commands) => LedgerCommandPalette.show(
      context,
      commands: [
        for (final c in commands) LedgerCommand(label: c, onPressed: () {}),
      ],
    ),
  );
}
