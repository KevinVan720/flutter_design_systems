import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

/// A combobox's list and a tag input's are a select's: the same rows at the same
/// place, their value, the pointer's row and the keys' marked alike.
void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => ApplianceApp(brightness: brightness, home: home),
    select: (options, value) => ApplianceSelect<String>(
      items: [
        for (final o in options) ApplianceSelectItem(value: o, label: Text(o)),
      ],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => ApplianceCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => ApplianceTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
  );
}
