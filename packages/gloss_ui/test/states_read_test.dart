// Every word of a part can be read in every state: at rest, with the keys on it, chosen, under the pointer and held.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'gloss_ui'),
    apps: {
      'light': (child) => GlossApp(brightness: Brightness.light, home: child),
      'dark': (child) => GlossApp(brightness: Brightness.dark, home: child),
      'high contrast': (child) => MediaQuery(
        data: const MediaQueryData(size: Size(800, 600), highContrast: true),
        child: GlossApp(brightness: Brightness.light, home: child),
      ),
    },
    parts: {
      'select': () => GlossSelect<String>(
        items: [
          for (final o in const ['Draft', 'Review', 'Final'])
            GlossSelectItem(value: o, label: Text(o)),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => GlossCombobox<String>(
        options: const ['Draft', 'Review', 'Final'],
        value: 'Review',
        onSelected: (_) {},
      ),
      'tag input': () => GlossTagInput<String>(
        options: const ['Draft', 'Review', 'Final'],
        values: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
