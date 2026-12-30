// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/fluent2_presets.dart';

void main() {
  for (final preset in fluent2Presets) {
    // Its letters are Windows' own, which a test has not.
    if (preset.id == 'desktop') continue;
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(Fluent2ThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'fluent2_design_ui'),
    app: (child) => Fluent2App(light: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          Fluent2TextField(controller: words, trailing: mark),
      'search box': (words, _) => Fluent2SearchBox(controller: words),
      'input group': (words, mark) =>
          Fluent2InputGroup(controller: words, trailing: mark),
      // With several lines its commands stand on a row of their own.
      'composer': (words, mark) =>
          Fluent2Composer(controller: words, onSend: (_) {}, actions: [mark]),
      'composer with a button': (words, mark) => Fluent2Composer(
        controller: words,
        onSend: (_) {},
        actions: [
          Fluent2IconButton(mark, semanticLabel: 'Attach', onPressed: () {}),
        ],
      ),
      'select': (words, _) => Fluent2Select<int>(
        options: [Fluent2Option(0, words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => Fluent2Combobox<int>(
        options: [Fluent2Option(0, words.text)],
        value: 0,
        onChanged: (_) {},
      ),
    },
  );
}
