import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

/// A combobox's list and a tag input's are a select's: the same rows at the same
/// place, their value, the pointer's row and the keys' marked alike.
void main() {
  testSelectBesideCombobox(
    // With its focus ring inside a field: outside, a combobox's list hangs clear
    // of the ring, which a select that is pressed doesn't have.
    app: (brightness, home) => RetroDesktopApp(
      theme: RetroDesktopThemeData.classic(brightness)
          .copyWith(focus: const RetroDesktopFocusRing(inside: true)),
      home: home,
    ),
    select: (options, value) => RetroDesktopSelect<String>(
      options: [for (final o in options) RetroDesktopOption(o, o)],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => RetroDesktopCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
  );
}
