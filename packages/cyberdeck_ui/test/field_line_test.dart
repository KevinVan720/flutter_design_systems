// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/cyberdeck_presets.dart';

// The tags stand over the field, which is a text field.
void main() {
  for (final preset in cyberdeckPresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(CyberdeckThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'cyberdeck_ui'),
    app: (child) => CyberdeckApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          CyberdeckTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => CyberdeckTextField(
        controller: words,
        trailing: CyberdeckIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => CyberdeckSearchField(controller: words),
      'input group': (words, mark) =>
          CyberdeckInputGroup(controller: words, suffix: mark),
      'select': (words, _) => CyberdeckSelect<int>(
        items: [CyberdeckSelectItem(value: 0, label: Text(words.text))],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => CyberdeckCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => CyberdeckTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => CyberdeckTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: CyberdeckIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
}
