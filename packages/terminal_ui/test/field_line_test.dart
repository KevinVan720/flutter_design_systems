// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/presets.dart';

void main() {
  for (final preset in termStylePresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(TermThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'terminal_ui'),
    app: (child) => TermApp(theme: theme(), home: child),
    // The grid's: every sign on a line is on its cells.
    within: 1,
    fields: {
      'text field': (words, mark) =>
          TermTextField(controller: words, suffix: mark),
      'select': (words, _) => TermSelect<int>(
        items: [TermSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => TermCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
  );
}
