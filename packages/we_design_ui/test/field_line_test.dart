// One line of words stands in the middle of its field, what stands beside it too,
// and a message field's button keeps to the last line.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void _nothing() {}

Widget _button(Widget mark) =>
    WeFieldButton(icon: mark, semanticLabel: 'Clear', onPressed: _nothing);

void main() => testFieldLine(
  loadFonts: () => loadFontManifest(package: 'we_design_ui'),
  app: (child) => WeApp(home: child),
  fields: {
    'text field': (words, mark) =>
        WeTextField(controller: words, trailing: _button(mark)),
    'search field': (words, mark) => WeSearchField(controller: words),
    'select': (words, mark) => WeSelect<String>(
      items: [WeSelectItem(value: words.text, label: words.text)],
      value: words.text,
      onChanged: (_) {},
    ),
    'combobox': (words, mark) => WeCombobox<String>(
      options: [words.text],
      displayStringForOption: (option) => option,
      value: words.text,
      onSelected: (_) {},
    ),
    'tag input': (words, mark) => WeTagInput<String>(
      values: const [],
      hintText: words.text,
      onChanged: (_) {},
    ),
  },
  messageFields: {
    'message field': (words, mark) => WeTextField(
      controller: words,
      minLines: 1,
      maxLines: 6,
      trailing: _button(mark),
    ),
    'message field with an icon at its end': (words, mark) => WeTextField(
      controller: words,
      minLines: 1,
      maxLines: 6,
      trailing: mark,
    ),
    'message field with any button at its end': (words, mark) => WeTextField(
      controller: words,
      minLines: 1,
      maxLines: 6,
      trailing: WeIconButton(
        icon: mark,
        semanticLabel: 'Send',
        onPressed: _nothing,
      ),
    ),
  },
);
