// Every word of a part can be read in every state: at rest, with the keys on it, chosen, under the pointer and held.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'streamline_ui'),
    apps: {
      'light': (child) =>
          StreamlineApp(brightness: Brightness.light, home: child),
      'dark': (child) =>
          StreamlineApp(brightness: Brightness.dark, home: child),
    },
    parts: {
      'select': () => StreamlineSelect<String>(
        items: [
          for (final o in const ['Draft', 'Review', 'Final'])
            StreamlineSelectItem(value: o, label: o),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => StreamlineCombobox<String>(
        options: const ['Draft', 'Review', 'Final'],
        displayStringForOption: (o) => o,
        value: 'Review',
        onSelected: (_) {},
      ),
      'tag input': () => StreamlineTagInput<String>(
        options: const ['Draft', 'Review', 'Final'],
        values: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
