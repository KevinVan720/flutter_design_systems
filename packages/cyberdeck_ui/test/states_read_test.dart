// Every word of a part can be read in every state: at rest, with the keys on it, chosen, under the pointer and held.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'cyberdeck_ui'),
    apps: {
      'light': (child) =>
          CyberdeckApp(brightness: Brightness.light, home: child),
      'dark': (child) => CyberdeckApp(brightness: Brightness.dark, home: child),
    },
    parts: {
      'select': () => CyberdeckSelect<String>(
        items: [
          for (final o in const ['Draft', 'Review', 'Final'])
            CyberdeckSelectItem(value: o, label: Text(o)),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => CyberdeckCombobox<String>(
        options: const ['Draft', 'Review', 'Final'],
        value: 'Review',
        onSelected: (_) {},
      ),
      'tag input': () => CyberdeckTagInput<String>(
        options: const ['Draft', 'Review', 'Final'],
        values: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
