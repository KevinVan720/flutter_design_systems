// A combobox's open list marks its value, the pointer's row and the keys' as the list of a select in a well does. A
// select on a key has its words further in, inside the key's walls, and so are its list's.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => KeycapApp(brightness: brightness, home: home),
    select: (options, value) => KeycapSelect<String>(
      items: [
        for (final o in options) KeycapSelectItem(value: o, label: Text(o)),
      ],
      value: value,
      onChanged: (_) {},
      well: true,
    ),
    combobox: (options, value) => KeycapCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => KeycapTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
  );
}
