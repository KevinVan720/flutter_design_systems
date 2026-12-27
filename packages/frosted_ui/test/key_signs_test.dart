// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => FrostedApp(home: home),
    ownTypeface: (home) => FrostedApp(
      theme: FrostedThemeData.opal().copyWith(
        typeface: const RawTypeface(family: 'Mine'),
      ),
      home: home,
    ),
    parts: () => [const FrostedKbd('⌘')],
  );
}
