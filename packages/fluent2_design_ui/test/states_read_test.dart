// Every word of a part can be read in every state: at rest, with the keys on it, chosen, under the pointer and held.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'fluent2_design_ui'),
    apps: {
      'light': (child) => Fluent2App(brightness: Brightness.light, home: child),
      'dark': (child) => Fluent2App(brightness: Brightness.dark, home: child),
      'high contrast': (child) => MediaQuery(
        data: const MediaQueryData(size: Size(800, 600), highContrast: true),
        child: Fluent2App(brightness: Brightness.light, home: child),
      ),
    },
    parts: {
      'select': () => Fluent2Select<String>(
        options: [
          for (final o in const ['Draft', 'Review', 'Final'])
            Fluent2Option(o, o),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'combobox': () => Fluent2Combobox<String>(
        options: [
          for (final o in const ['Draft', 'Review', 'Final'])
            Fluent2Option(o, o),
        ],
        value: 'Review',
        onChanged: (_) {},
      ),
      'tag input': () => Fluent2MultiSelect<String>(
        options: [
          for (final o in const ['Draft', 'Review', 'Final'])
            Fluent2Option(o, o),
        ],
        selected: const ['Review'],
        onChanged: (_) {},
      ),
    },
  );
}
