// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'studio_ui'),
    app: (child) => StudioApp(home: child),
    fields: {
      'text field': (words, mark) =>
          StudioTextField(controller: words, suffix: mark),
      'text field with a button': (words, mark) => StudioTextField(
        controller: words,
        suffix: StudioIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
      'search field': (words, _) => StudioSearchField(controller: words),
      'select': (words, _) => StudioSelect<String>(
        items: [
          for (final o in [words.text]) StudioSelectItem(value: o, label: o),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => StudioCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
        labelOf: (o) => o,
      ),
    },
    messageFields: {
      'message field': (words, mark) => StudioTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: mark,
      ),
      'message field with a button': (words, mark) => StudioTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: StudioIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
    },
  );
}
