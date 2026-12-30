// One line of words stands in the middle of its field, what stands beside it too,
// and a message field's button keeps to the last line.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void _nothing() {}

Widget _button(Widget mark) =>
    HyperFieldButton(icon: mark, semanticLabel: 'Clear', onPressed: _nothing);

void main() => testFieldLine(
  loadFonts: () => loadFontManifest(package: 'hyper_design_ui'),
  app: (child) => HyperApp(home: child),
  fields: {
    'text field': (words, mark) =>
        HyperTextField(controller: words, trailing: _button(mark)),
    'search field': (words, mark) => HyperSearchField(controller: words),
    'select': (words, mark) => HyperSelect<String>(
      items: [HyperSelectItem(value: words.text, label: words.text)],
      value: words.text,
      onChanged: (_) {},
    ),
    'combobox': (words, mark) => HyperCombobox<String>(
      options: [words.text],
      displayStringForOption: (option) => option,
      value: words.text,
      onSelected: (_) {},
    ),
    'tag input': (words, mark) => HyperTagInput<String>(
      values: const [],
      hintText: words.text,
      onChanged: (_) {},
    ),
  },
  messageFields: {
    'message field': (words, mark) => HyperTextField(
      controller: words,
      minLines: 1,
      maxLines: 6,
      trailing: _button(mark),
    ),
    'message field with a mark': (words, mark) => HyperTextField(
      controller: words,
      minLines: 1,
      maxLines: 6,
      trailing: mark,
    ),
    'message field with a round button': (words, mark) => HyperTextField(
      controller: words,
      minLines: 1,
      maxLines: 6,
      trailing: HyperIconButton(
        icon: mark,
        semanticLabel: 'Send',
        onPressed: _nothing,
      ),
    ),
  },
);
