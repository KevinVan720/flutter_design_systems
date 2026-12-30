// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    // All of it stands on the grid of art pixels, one of which is two high.
    within: 2,
    loadFonts: () => loadFontManifest(package: 'pixel_art_ui'),
    app: (child) => PixelApp(home: child),
    fields: {
      'text field': (words, mark) =>
          PixelTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => PixelTextField(
        controller: words,
        trailing: PixelFieldButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => PixelSearchField(controller: words),
      'select': (words, _) => PixelSelect<String>(
        items: [
          for (final o in [words.text]) PixelSelectItem(value: o, label: o),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => PixelCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => PixelTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => PixelTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: PixelFieldButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
}
