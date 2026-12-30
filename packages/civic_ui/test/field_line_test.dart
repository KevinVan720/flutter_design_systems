// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/presets.dart';

void main() {
  for (final preset in civicStylePresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(CivicThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'civic_ui'),
    app: (child) => CivicApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          CivicTextField(controller: words, suffix: mark),
      'text field with an icon': (words, mark) =>
          CivicTextField(controller: words, suffixIcon: mark),
      'select': (words, _) => CivicSelect<int>(
        items: [CivicSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => CivicCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'text area': (words, _) =>
          CivicTextArea(controller: words, minLines: 1, maxLines: 6),
    },
  );
}
