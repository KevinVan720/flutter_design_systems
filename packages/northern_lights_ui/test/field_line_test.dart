// The words of every field stand in its middle, and what stands beside them on
// the same line does too.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'northern_lights_ui'),
    app: (child) => AuroraApp(home: child),
    fields: {
      'text field': (words, mark) =>
          AuroraTextField(controller: words, trailing: mark),
      'search field': (words, _) => AuroraSearchField(controller: words),
      'select': (words, _) => AuroraSelect<int>(
        items: [AuroraSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => AuroraCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
      'tag input': (words, _) =>
          AuroraTagInput<String>(values: [words.text], onChanged: (_) {}),
    },
    messageFields: {
      'message field': (words, mark) => AuroraTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: AuroraFieldButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
}
