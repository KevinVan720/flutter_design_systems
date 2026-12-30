// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'retro_desktop_ui'),
    app: (child) => RetroDesktopApp(home: child),
    fields: {
      'text field': (words, mark) =>
          RetroDesktopTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => RetroDesktopTextField(
        controller: words,
        trailing: RetroDesktopIconButton(
          mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'select': (words, _) => RetroDesktopSelect<int>(
        options: [RetroDesktopOption(0, words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => RetroDesktopCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
  );
}
