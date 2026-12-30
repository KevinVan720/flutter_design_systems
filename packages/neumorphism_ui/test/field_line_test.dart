// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'neumorphism_ui'),
    app: (child) => NeumorphicApp(home: child),
    fields: {
      'text field': (words, mark) =>
          NeumorphicTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => NeumorphicTextField(
        controller: words,
        trailing: NeumorphicIconButton(
          mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) =>
          NeumorphicSearchField(hintText: '', controller: words),
      'select': (words, _) => NeumorphicSelect<String>(
        options: [
          for (final o in [words.text]) NeumorphicMenuItem(o, label: Text(o)),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => NeumorphicCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => NeumorphicTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => NeumorphicTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: NeumorphicIconButton(
          mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
}
