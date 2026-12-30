// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_line.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/presets.dart';

void main() {
  for (final preset in comicStylePresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(ComicThemeData Function() theme) {
  testFieldLine(
    loadFonts: comicLoadFonts,
    app: (child) => ComicApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          ComicTextField(controller: words, trailing: mark),
      'select': (words, _) => ComicSelect<int>(
        options: [ComicSelectOption(0, words.text)],
        value: 0,
        onChanged: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => ComicTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => ComicTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: ComicIconButton(
          mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
}
