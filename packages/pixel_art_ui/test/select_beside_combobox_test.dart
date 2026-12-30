import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

/// A combobox's list and a tag input's are a select's: the same rows at the same
/// place, their value, the pointer's row and the keys' marked alike.
void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => PixelApp(brightness: brightness, home: home),
    select: (options, value) => PixelSelect<String>(
      items: [for (final o in options) PixelSelectItem(value: o, label: o)],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => PixelCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => PixelTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
  );
}
