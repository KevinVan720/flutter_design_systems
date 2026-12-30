// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The mark over the middle of the whole key: a key's own sign stands on its face,
// over the key's foot.
Widget _send(Widget mark) => Stack(
  alignment: Alignment.center,
  children: [
    KeycapIconButton(
      icon: const SizedBox.square(dimension: 16),
      semanticLabel: 'Send',
      onPressed: () {},
    ),
    mark,
  ],
);

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'keycap_ui'),
    app: (child) => KeycapApp(home: child),
    fields: {
      'text field': (words, mark) =>
          KeycapTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) =>
          KeycapTextField(controller: words, trailing: _send(mark)),
      'search field': (words, _) => KeycapSearchField(controller: words),
      // On a key its words stand on the key's face.
      'select in a well': (words, _) => KeycapSelect<int>(
        items: [KeycapSelectItem(value: 0, label: Text(words.text))],
        value: 0,
        onChanged: (_) {},
        well: true,
      ),
      'combobox': (words, _) => KeycapCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => KeycapTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => KeycapTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: _send(mark),
      ),
    },
  );
}
