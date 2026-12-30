// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'minimal_ui'),
    app: (child) => MinimalApp(home: child),
    fields: {
      'text field': (words, mark) =>
          MinimalTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => MinimalTextField(
        controller: words,
        trailing: MinimalIconButton(
          mark,
          semanticLabel: 'Send',
          size: MinimalButtonSize.small,
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => MinimalSearchField(controller: words),
    },
    messageFields: {
      'message field': (words, mark) => MinimalTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => MinimalTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: MinimalIconButton(
          mark,
          semanticLabel: 'Send',
          size: MinimalButtonSize.small,
          onPressed: () {},
        ),
      ),
    },
  );
}
