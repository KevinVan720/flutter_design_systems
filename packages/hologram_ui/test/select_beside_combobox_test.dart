// A combobox's open list marks its value, the pointer's row and the keys' as a select's does.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => HologramApp(brightness: brightness, home: home),
    select: (options, value) => HologramSelect<String>(
      items: [for (final o in options) HologramSelectItem(value: o, label: o)],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => HologramCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => HologramTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
  );
}
