// Every word of a part can be read in every state: at rest, with the keys on it, chosen, under the pointer and held.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'civic_ui'),
    apps: {
      'light': (child) => CivicApp(brightness: Brightness.light, home: child),
      'dark': (child) => CivicApp(brightness: Brightness.dark, home: child),
    },
    parts: {
      'select': () => CivicSelect<String>(
        items: [
          for (final o in const ['Draft', 'Review', 'Final'])
            CivicSelectItem(value: o, label: o),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => CivicCombobox<String>(
        options: const ['Draft', 'Review', 'Final'],
        value: 'Review',
        onSelected: (_) {},
      ),
      'tag input': () => CivicMultiSelect<String>(
        options: const ['Draft', 'Review', 'Final'],
        values: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
