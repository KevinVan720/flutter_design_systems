// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'appliance_ui'),
    app: (child) => ApplianceApp(home: child),
    fields: {
      'text field': (words, mark) =>
          ApplianceTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => ApplianceTextField(
        controller: words,
        trailing: ApplianceIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => ApplianceSearchField(controller: words),
      'select': (words, _) => ApplianceSelect<String>(
        items: [
          for (final o in [words.text])
            ApplianceSelectItem(value: o, label: Text(o)),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => ApplianceCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => ApplianceTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => ApplianceTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: ApplianceIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
}
