import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

/// A combobox's list and a tag input's are a select's: the same rows at the same
/// place, their value, the pointer's row and the keys' marked alike.
void main() {
  testSelectBesideCombobox(
    app: (brightness, home) =>
        NeumorphicApp(brightness: brightness, home: home),
    select: (options, value) => NeumorphicSelect<String>(
      options: [for (final o in options) NeumorphicMenuItem(o, label: Text(o))],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => NeumorphicCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => NeumorphicMultiSelect<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
  );
}
