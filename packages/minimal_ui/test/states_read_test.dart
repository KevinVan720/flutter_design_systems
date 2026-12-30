import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'minimal_ui'),
    apps: {
      'light': (child) => MinimalApp(brightness: Brightness.light, home: child),
      'dark': (child) => MinimalApp(brightness: Brightness.dark, home: child),
      'high contrast': (child) => MediaQuery(
        data: const MediaQueryData(size: Size(800, 600), highContrast: true),
        child: MinimalApp(brightness: Brightness.light, home: child),
      ),
    },
    parts: {
      'select': () => MinimalSelect<String>(
        labelText: 'Size',
        options: [
          for (final o in const ['Draft', 'Review', 'Final'])
            MinimalSelectOption(o, o),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => MinimalCombobox<String>(
        labelText: 'Size',
        options: const ['Draft', 'Review', 'Final'],
        value: 'Review',
        onSelected: (_) {},
      ),
      'tag input': () => MinimalMultiSelect<String>(
        options: const ['Draft', 'Review', 'Final'],
        values: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
