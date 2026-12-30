// The words of a field and what stands beside them have one middle, and what stands at the end of a message field keeps to
// its last line.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'polariscope_ui'),
    app: (child) => PolariscopeApp(home: child),
    fields: {
      'text field': (words, mark) =>
          PolariscopeTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => PolariscopeTextField(
        controller: words,
        trailing: PolariscopeIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => PolariscopeSearchField(controller: words),
      'select': (words, _) => PolariscopeSelect<String>(
        items: [
          for (final o in [words.text])
            PolariscopeSelectItem(value: o, label: o),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => PolariscopeCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
        displayStringForOption: (o) => o,
      ),
    },
    messageFields: {
      'message field': (words, mark) => PolariscopeTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => PolariscopeTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: PolariscopeIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
}
