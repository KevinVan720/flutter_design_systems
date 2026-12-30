// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/streamline_presets.dart';

void main() {
  for (final preset in streamlinePresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(StreamlineThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'streamline_ui'),
    app: (child) => StreamlineApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          StreamlineTextField(controller: words, trailing: mark),
      'search field': (words, _) => StreamlineSearchField(controller: words),
      'input group': (words, mark) =>
          StreamlineInputGroup(controller: words, trailing: mark),
      'select': (words, _) => StreamlineSelect<int>(
        items: [StreamlineSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => StreamlineCombobox<String>(
        options: [words.text],
        displayStringForOption: (o) => o,
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => StreamlineTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => StreamlineTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: StreamlineIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
}
