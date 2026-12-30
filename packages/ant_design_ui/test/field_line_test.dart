// The words of every field stand in its middle, and what stands beside them on
// the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';

import 'support.dart';

void main() {
  testFieldLine(
    loadFonts: loadFonts,
    app: (child) => AntApp(home: child),
    fields: {
      'input': (words, mark) => AntInput(controller: words, suffix: mark),
      'text area': (words, _) =>
          AntInput(controller: words, minLines: 1, maxLines: 6),
      'search': (words, _) => AntSearch(controller: words),
      'select': (words, _) => AntSelect<int>(
        options: [AntSelectOption(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'auto complete': (words, _) => AntAutoComplete<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
      'multi select': (words, _) =>
          AntMultiSelect<String>(values: [words.text], onChanged: (_) {}),
    },
  );
  testFieldHeight(
    loadFonts: loadFonts,
    app: (child) => AntApp(home: child),
    fields: {
      'text field': () => AntInput(controller: _words('')),
      'text field with a sign': () =>
          AntInput(controller: _words('Hall'), suffix: _sign),
      'text field with a button': () => AntInput(
        controller: _words('Hall'),
        suffix: AntButton.icon(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          AntInput(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => AntInput(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        suffix: AntButton.icon(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'number field': () => AntInputNumber(value: 2, onChanged: (_) {}),
      'date picker': () => AntDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => AntDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time picker': () => AntTimePicker(value: null, onChanged: (_) {}),
      'multi-select': () =>
          AntMultiSelect<String>(values: const [], onChanged: (_) {}),
      'multi-select with a tag': () =>
          AntMultiSelect<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          AntAutoComplete<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => AntAutoComplete<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => AntSelect<int>(
        options: [const AntSelectOption(value: 0, label: 'Hall')],
        value: 0,
        onChanged: (_) {},
      ),
    },
  );
  // Ant Design Mobile's search bar, in a height of its own on a phone.
  testFieldHeight(
    loadFonts: loadFonts,
    app: (child) => AntApp(home: child),
    fields: {
      'search field': () => AntSearch(controller: _words('')),
      'search field with words': () => AntSearch(controller: _words('Hall')),
    },
  );
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
