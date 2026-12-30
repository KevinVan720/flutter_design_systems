// Every word of a part can be read in every state: at rest, with the keys on it, chosen, under the pointer and held.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'terminal_ui'),
    apps: {
      'light': (child) => TermApp(brightness: Brightness.light, home: child),
      'dark': (child) => TermApp(brightness: Brightness.dark, home: child),
    },
    parts: {
      'select': () => TermSelect<String>(
        items: [
          for (final o in const ['Draft', 'Review', 'Final'])
            TermSelectItem(value: o, label: o),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => TermCombobox<String>(
        options: const ['Draft', 'Review', 'Final'],
        value: 'Review',
        onSelected: (_) {},
      ),
      'tag input': () => TermTagInput<String>(
        options: const ['Draft', 'Review', 'Final'],
        values: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
