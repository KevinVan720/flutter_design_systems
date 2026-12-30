// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _send(Widget mark) =>
    HologramIconButton(icon: mark, semanticLabel: 'Send', onPressed: () {});

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'hologram_ui'),
    app: (child) => HologramApp(home: child),
    fields: {
      'text field': (words, mark) =>
          HologramTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) =>
          HologramTextField(controller: words, trailing: _send(mark)),
      'search field': (words, _) => HologramSearchField(controller: words),
      'select': (words, _) => HologramSelect<int>(
        items: [HologramSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => HologramCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => HologramTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => HologramTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: _send(mark),
      ),
    },
  );
}
