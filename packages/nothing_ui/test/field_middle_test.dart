// Every field with words in it: one line of them stands in the field's middle, what
// stands beside it too, and a button beside several lines keeps to the last.
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;
import 'package:ui_core_test/field_line.dart';

// [mark] in the button that a field has at its end.
Widget _button(Widget mark) =>
    NothingFieldButton(icon: mark, semanticLabel: 'Clear', onPressed: () {});

final Map<String, FieldOfWords> _fields = {
  'text field': (words, mark) =>
      NothingTextField(controller: words, trailing: _button(mark)),
  'text field without a button': (words, _) =>
      NothingTextField(controller: words),
  'search field': (words, _) => NothingSearchField(controller: words),
  'combobox': (words, _) => NothingCombobox<String>(
    controller: words,
    options: [words.text],
    displayStringForOption: (words) => words,
    onSelected: (_) {},
  ),
  'tag input': (words, _) => NothingTagInput<String>(
    controller: words,
    values: const [],
    onChanged: (_) {},
  ),
  'select': (words, _) => NothingSelect<String>(
    items: [NothingSelectItem(value: words.text, label: words.text)],
    value: words.text,
    onChanged: (_) {},
  ),
};

final Map<String, FieldOfWords> _messageFields = {
  'message field': (words, mark) => NothingTextField(
    controller: words,
    minLines: 1,
    maxLines: 6,
    trailing: _button(mark),
  ),
  'message field with a mark': (words, mark) => NothingTextField(
    controller: words,
    minLines: 1,
    maxLines: 6,
    trailing: mark,
  ),
  'message field with a round button': (words, mark) => NothingTextField(
    controller: words,
    minLines: 1,
    maxLines: 6,
    trailing: NothingIconButton(
      icon: mark,
      semanticLabel: 'Send',
      onPressed: () {},
    ),
  ),
  'field of several lines': (words, mark) => NothingTextField(
    controller: words,
    minLines: 1,
    maxLines: 4,
    trailing: _button(mark),
  ),
};

void main() {
  group('with a finger,', () {
    testFieldLine(
      loadFonts: nothingLoadFonts,
      app: (child) => NothingApp(home: child),
      fields: _fields,
      messageFields: _messageFields,
      // A field of these sizes on a computer begins between two of the screen's
      // pixels, and Linux draws letters on whole ones: a third of a pixel more.
      within: .7,
    );
  });

  group('with a mouse,', () {
    testFieldLine(
      loadFonts: nothingLoadFonts,
      app: (child) => RawPlatformScope(
        platform: TargetPlatform.macOS,
        child: NothingApp(
          theme: NothingThemeData.light(density: NothingDensity.compact),
          home: child,
        ),
      ),
      fields: _fields,
      messageFields: _messageFields,
    );
  });
}
