// The words of every field stand in its middle, and what stands beside them on
// the same line does too.
import 'package:ant_design_ui/ant_design_ui.dart';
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
}
