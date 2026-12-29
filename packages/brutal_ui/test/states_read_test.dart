// Every word of a part can be read in every state: at rest, with the keys on it, chosen, under the pointer and held.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'brutal_ui'),
    apps: {
      'light': (child) => BrutalApp(brightness: Brightness.light, home: child),
      'dark': (child) => BrutalApp(brightness: Brightness.dark, home: child),
    },
    parts: {
      'select': () => BrutalSelect<String>(
        items: [
          for (final o in const ['Draft', 'Review', 'Final'])
            BrutalSelectItem(value: o, label: Text(o)),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => BrutalCombobox<String>(
        options: const ['Draft', 'Review', 'Final'],
        displayStringForOption: (o) => o,
        value: 'Review',
        onSelected: (_) {},
      ),
      'tag input': () => BrutalTagInput<String>(
        options: const ['Draft', 'Review', 'Final'],
        displayStringForOption: (o) => o,
        values: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
