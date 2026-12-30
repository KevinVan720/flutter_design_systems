// A combobox's open list marks its value, the pointer's row and the keys' as a select's does.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => LacquerApp(brightness: brightness, home: home),
    select: (options, value) => LacquerSelect<String>(
      items: [
        for (final o in options) LacquerSelectItem(value: o, label: Text(o)),
      ],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => LacquerCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => LacquerTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
  );
}
