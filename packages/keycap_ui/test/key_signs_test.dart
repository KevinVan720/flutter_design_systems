// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => KeycapApp(home: home),
    ownTypeface: (home) => KeycapApp(
      theme: KeycapThemeData.from(
        brightness: Brightness.light,
        typeface: const RawTypeface(family: 'Mine'),
      ),
      home: home,
    ),
    parts: () => [const KeycapKbd(Text('⌘'))],
  );
}
