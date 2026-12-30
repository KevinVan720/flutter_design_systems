import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'hologram_ui'),
    apps: {
      'light': (child) =>
          HologramApp(brightness: Brightness.light, home: child),
      'dark': (child) => HologramApp(brightness: Brightness.dark, home: child),
      'high contrast': (child) => MediaQuery(
        data: const MediaQueryData(size: Size(800, 600), highContrast: true),
        child: HologramApp(brightness: Brightness.light, home: child),
      ),
    },
    parts: {
      'select': () => HologramSelect<String>(
        items: [
          for (final o in const ['Draft', 'Review', 'Final'])
            HologramSelectItem(value: o, label: o),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => HologramCombobox<String>(
        options: const ['Draft', 'Review', 'Final'],
        value: 'Review',
        onSelected: (_) {},
      ),
      'tag input': () => HologramTagInput<String>(
        options: const ['Draft', 'Review', 'Final'],
        values: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
