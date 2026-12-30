// Every word of a part can be read in every state: at rest, with the keys on it, chosen, under the pointer and held.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'carbon_ui'),
    apps: {
      'light': (child) => CarbonApp(brightness: Brightness.light, home: child),
      'dark': (child) => CarbonApp(brightness: Brightness.dark, home: child),
      'high contrast': (child) => MediaQuery(
        data: const MediaQueryData(size: Size(800, 600), highContrast: true),
        child: CarbonApp(brightness: Brightness.light, home: child),
      ),
    },
    parts: {
      'select': () => CarbonSelect<String>(
        items: [
          for (final o in const ['Draft', 'Review', 'Final'])
            CarbonSelectItem(value: o, label: o),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => CarbonCombobox<String>(
        options: const ['Draft', 'Review', 'Final'],
        value: 'Review',
        onSelected: (_) {},
      ),
      'tag input': () => CarbonTagInput<String>(
        options: const ['Draft', 'Review', 'Final'],
        values: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
