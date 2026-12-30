// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'clay_ui'),
    app: (child) => ClayApp(home: child),
    fields: {
      'text field': (words, mark) =>
          ClayTextField(controller: words, suffix: mark),
      'text field with a button': (words, mark) => ClayTextField(
        controller: words,
        suffix: ClayIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
      'search field': (words, _) => ClaySearchField(controller: words),
      'select': (words, _) => ClaySelect<String>(
        items: [
          for (final o in [words.text])
            ClaySelectItem(value: o, label: Text(o)),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => ClayCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => ClayTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: mark,
      ),
      'message field with a button': (words, mark) => ClayTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: ClayIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
    },
  );
}
