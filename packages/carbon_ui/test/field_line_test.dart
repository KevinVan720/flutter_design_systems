// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/carbon_presets.dart';

void main() {
  for (final preset in carbonPresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(CarbonThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'carbon_ui'),
    app: (child) => CarbonApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          CarbonTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => CarbonTextField(
        controller: words,
        trailing: CarbonIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => CarbonSearchField(controller: words),
      'input group': (words, _) => CarbonInputGroup(controller: words),
      'select': (words, _) => CarbonSelect<int>(
        items: [CarbonSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => CarbonCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
      'tag input': (words, _) =>
          CarbonTagInput<String>(values: [words.text], onChanged: (_) {}),
    },
    // As the send button of IBM's own chat field (carbon-ai-chat).
    endOnFirstLine: true,
    messageFields: {
      'message field': (words, mark) => CarbonTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => CarbonTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: CarbonIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
}
