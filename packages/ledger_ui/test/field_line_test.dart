// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/ledger_presets.dart';

void main() {
  for (final preset in ledgerPresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(LedgerThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'ledger_ui'),
    app: (child) => LedgerApp(theme: theme(), currency: 'USD', home: child),
    fields: {
      'text field': (words, mark) =>
          LedgerTextField(controller: words, trailing: mark),
      'search field': (words, _) => LedgerSearchField(controller: words),
      'input group': (words, mark) =>
          LedgerInputGroup(controller: words, action: mark),
      'select': (words, _) => LedgerSelect<int>(
        items: [LedgerSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => LedgerCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => LedgerTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
    },
  );
}
