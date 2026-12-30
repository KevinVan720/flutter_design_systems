import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

/// A combobox's list and a tag input's are a select's: the same rows at the same
/// place, their value, the pointer's row and the keys' marked alike.
void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => SketchApp(brightness: brightness, home: home),
    select: (options, value) => SketchSelect<String>(
      items: [for (final o in options) SketchSelectItem(value: o, label: o)],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => SketchCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => SketchTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
  );
}
