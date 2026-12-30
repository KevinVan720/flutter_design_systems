import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

/// A combobox's list and a tag input's are a select's: the same rows at the same
/// place, their value, the pointer's row and the keys' marked alike.
void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => MinimalApp(brightness: brightness, home: home),
    select: (options, value) => MinimalSelect<String>(
      labelText: 'Size',
      options: [for (final o in options) MinimalSelectOption(o, o)],
      value: value,
      onChanged: (_) {},
    ),
    // A list's words stand under its field's: in a form's row 4 px further in than
    // in a field, so this one's words start there too.
    combobox: (options, value) => MinimalCombobox<String>(
      labelText: 'Size',
      style: const MinimalStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
      ),
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => MinimalMultiSelect<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
  );
}
