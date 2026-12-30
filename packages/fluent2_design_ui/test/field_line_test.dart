// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_height.dart';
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
  // Fluent's own tag picker is 2 higher with a row of tags.
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'fluent2_design_ui'),
    app: (child) => Fluent2App(light: theme(), home: child),
    fields: {
      'text field': () => Fluent2TextField(controller: _words('')),
      'text field with a sign': () =>
          Fluent2TextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => Fluent2TextField(
        controller: _words('Hall'),
        trailing: Fluent2IconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => Fluent2SearchBox(controller: _words('')),
      'search field with words': () =>
          Fluent2SearchBox(controller: _words('Hall')),
      'password field': () => Fluent2PasswordField(controller: _words('Hall')),
      'input group': () => Fluent2InputGroup(controller: _words('Hall')),
      'input group with a button': () => Fluent2InputGroup(
        controller: _words('Hall'),
        trailing: Fluent2IconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'date picker': () =>
          Fluent2DatePicker(value: DateTime(2026, 6, 18), onChanged: (_) {}),
      'date and time field': () => Fluent2DateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'multi-select': () => Fluent2MultiSelect<int>(
        options: [const Fluent2Option(0, 'Hall')],
        selected: const [],
        onChanged: (_) {},
      ),
      'combobox': () => Fluent2Combobox<int>(
        options: [const Fluent2Option(0, 'Hall')],
        value: null,
        onChanged: (_) {},
      ),
      'combobox with a value': () => Fluent2Combobox<int>(
        options: [const Fluent2Option(0, 'Hall')],
        value: 0,
        onChanged: (_) {},
      ),
      'select': () => Fluent2Select<int>(
        options: [const Fluent2Option(0, 'Hall')],
        value: 0,
        onChanged: (_) {},
      ),
    },
  );
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
