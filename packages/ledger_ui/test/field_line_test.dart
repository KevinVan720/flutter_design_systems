// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_height.dart';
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
  // A date picker is a line of the ledger with its date on a slip.
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'ledger_ui'),
    app: (child) => LedgerApp(theme: theme(), currency: 'USD', home: child),
    fields: {
      'text field': () => LedgerTextField(controller: _words('')),
      'text field with a sign': () =>
          LedgerTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => LedgerTextField(
        controller: _words('Hall'),
        trailing: LedgerIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          LedgerTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => LedgerTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: LedgerIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'password field': () => LedgerPasswordField(controller: _words('Hall')),
      'input group': () => LedgerInputGroup(controller: _words('Hall')),
      'input group with a button': () => LedgerInputGroup(
        controller: _words('Hall'),
        action: LedgerIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'date field': () =>
          LedgerDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
      'date range field': () => LedgerDateRangeField(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => LedgerDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'multi-select': () =>
          LedgerMultiSelect<String>(values: const [], onChanged: (_) {}),
      'multi-select with a tag': () =>
          LedgerMultiSelect<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          LedgerCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => LedgerCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => LedgerSelect<int>(
        items: [const LedgerSelectItem(value: 0, label: 'Hall')],
        value: 0,
        onChanged: (_) {},
      ),
    },
  );
  // A search field is a slip of 46 under both.
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'ledger_ui'),
    app: (child) => LedgerApp(theme: theme(), currency: 'USD', home: child),
    fields: {
      'search field': () => LedgerSearchField(controller: _words('')),
      'search field with words': () =>
          LedgerSearchField(controller: _words('Hall')),
    },
  );
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
