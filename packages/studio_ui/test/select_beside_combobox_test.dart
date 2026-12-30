import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

/// A combobox's list and a tag input's are a select's: the same rows at the same
/// place, their value, the pointer's row and the keys' marked alike.
void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => StudioApp(brightness: brightness, home: home),
    select: (options, value) => StudioSelect<String>(
      items: [for (final o in options) StudioSelectItem(value: o, label: o)],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => StudioCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
      labelOf: (o) => o,
    ),
    tagInput: (options) => StudioTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
      labelOf: (o) => o,
    ),
  );
}
