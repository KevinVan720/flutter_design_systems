// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _send(Widget mark) =>
    LacquerIconButton(icon: mark, semanticLabel: 'Send', onPressed: () {});

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'lacquer_ui'),
    app: (child) => LacquerApp(home: child),
    fields: {
      'text field': (words, mark) =>
          LacquerTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) =>
          LacquerTextField(controller: words, trailing: _send(mark)),
      'search field': (words, _) => LacquerSearchField(controller: words),
      'select': (words, _) => LacquerSelect<int>(
        items: [LacquerSelectItem(value: 0, label: Text(words.text))],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => LacquerCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => LacquerTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => LacquerTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: _send(mark),
      ),
    },
  );
}
