// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/brutal_presets.dart';

void main() {
  for (final preset in brutalPresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(BrutalThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'brutal_ui'),
    app: (child) => BrutalApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          BrutalTextField(controller: words, suffix: mark),
      'search field': (words, _) => BrutalSearchField(controller: words),
      'input group': (words, _) => BrutalInputGroup(controller: words),
      'select': (words, _) => BrutalSelect<int>(
        items: [BrutalSelectItem(value: 0, label: Text(words.text))],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => BrutalCombobox<String>(
        options: [words.text],
        displayStringForOption: (o) => o,
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => BrutalTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: mark,
      ),
      'message field with a button': (words, mark) => BrutalTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: BrutalIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
    },
  );
}
