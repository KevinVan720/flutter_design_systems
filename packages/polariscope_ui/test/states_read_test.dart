// The states of the rows in an open list can be told apart and their words can be read.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'polariscope_ui'),
    apps: {
      'light': (child) =>
          PolariscopeApp(brightness: Brightness.light, home: child),
      'dark': (child) =>
          PolariscopeApp(brightness: Brightness.dark, home: child),
      'high contrast': (child) => MediaQuery(
        data: const MediaQueryData(size: Size(800, 600), highContrast: true),
        child: PolariscopeApp(brightness: Brightness.light, home: child),
      ),
    },
    parts: {
      'select': () => PolariscopeSelect<String>(
        items: [
          for (final o in const ['Draft', 'Review', 'Final'])
            PolariscopeSelectItem(value: o, label: o),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => PolariscopeCombobox<String>(
        options: const ['Draft', 'Review', 'Final'],
        value: 'Review',
        onSelected: (_) {},
        displayStringForOption: (o) => o,
      ),
      'tag input': () => PolariscopeTagInput<String>(
        options: const ['Draft', 'Review', 'Final'],
        values: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
