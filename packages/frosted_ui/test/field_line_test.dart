// The words of every field stand in the middle of its well, and what stands beside
// them on the same line does too. In a message field what stands at the end keeps
// to the last line.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

const _label = SizedBox.shrink();

// [field], whose label is empty, with the same room under it as the label's place
// leaves over it: its middle is the well's.
Widget _well(Widget field) => Padding(
  padding: const EdgeInsets.only(bottom: FrostedChromeMetrics.fieldLabelGap),
  child: field,
);

Widget _button(Widget mark) =>
    FrostedIconButton(mark, semanticLabel: 'Send', onPressed: () {});

void main() => testFieldLine(
  loadFonts: () => loadFontManifest(package: 'frosted_ui'),
  app: (child) => FrostedApp(home: child),
  fields: {
    'text field': (words, mark) => _well(
      FrostedTextField(label: _label, controller: words, trailing: mark),
    ),
    'text field with a button': (words, mark) => _well(
      FrostedTextField(
        label: _label,
        controller: words,
        trailing: _button(mark),
      ),
    ),
    'search field': (words, _) => FrostedSearchField(controller: words),
    'select': (words, _) => _well(
      FrostedSelect<String>(
        label: _label,
        options: [FrostedSelectOption(words.text, Text(words.text))],
        value: words.text,
        onChanged: (_) {},
      ),
    ),
    'combobox': (words, _) => _well(
      FrostedCombobox<String>(
        label: _label,
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    ),
  },
  messageFields: {
    'message field': (words, mark) => _well(
      FrostedTextField(
        label: _label,
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
    ),
    'message field with a button': (words, mark) => _well(
      FrostedTextField(
        label: _label,
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: _button(mark),
      ),
    ),
    'composer': (words, _) =>
        FrostedComposer(controller: words, onSend: (_) {}, onAttach: () {}),
  },
);
