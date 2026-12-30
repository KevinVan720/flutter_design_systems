import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

/// A combobox's list and a tag input's are a select's: the same rows at the same
/// place, their value, the pointer's row and the keys' marked alike.
void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => ClayApp(brightness: brightness, home: home),
    select: (options, value) => ClaySelect<String>(
      items: [
        for (final o in options) ClaySelectItem(value: o, label: Text(o)),
      ],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => ClayCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => ClayTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
  );
}
