import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

/// A combobox's list and a tag input's are a select's: the same rows at the same
/// place, their value, the pointer's row and the keys' marked alike.
void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => FrostedApp(brightness: brightness, home: home),
    // Named by nothing that is drawn: over its field a list lies on the name.
    select: (options, value) => FrostedSelect<String>(
      label: const SizedBox.shrink(),
      options: [for (final o in options) FrostedSelectOption(o, Text(o))],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => FrostedCombobox<String>(
      label: const SizedBox.shrink(),
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => FrostedMultiSelect<String>(
      label: const SizedBox.shrink(),
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
  );
}
