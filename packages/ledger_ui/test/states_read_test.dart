// Every word of a part can be read in every state: at rest, with the keys on it, chosen, under the pointer and held.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'ledger_ui'),
    apps: {
      'light': (child) =>
          LedgerApp(currency: 'USD', brightness: Brightness.light, home: child),
      'dark': (child) =>
          LedgerApp(currency: 'USD', brightness: Brightness.dark, home: child),
    },
    parts: {
      'select': () => LedgerSelect<String>(
        items: [
          for (final o in const ['Draft', 'Review', 'Final'])
            LedgerSelectItem(value: o, label: o),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => LedgerCombobox<String>(
        options: const ['Draft', 'Review', 'Final'],
        value: 'Review',
        onSelected: (_) {},
      ),
      'tag input': () => LedgerMultiSelect<String>(
        options: const ['Draft', 'Review', 'Final'],
        values: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
