// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'gloss_ui'),
    app: (child) => GlossApp(home: child),
    fields: {
      'text field': (words, mark) =>
          GlossTextField(controller: words, suffix: mark),
      'text field with a button': (words, mark) => GlossTextField(
        controller: words,
        suffix: GlossIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
      'search field': (words, _) => GlossSearchField(controller: words),
      'input group': (words, mark) =>
          GlossInputGroup(controller: words, trailing: mark),
      'select': (words, _) => GlossSelect<int>(
        items: [GlossSelectItem(value: 0, label: Text(words.text))],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => GlossCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => GlossTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: mark,
      ),
      'message field with a button': (words, mark) => GlossTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: GlossIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
      'text area': (words, _) =>
          GlossTextArea(controller: words, minLines: 1, maxLines: 6),
    },
  );
}
