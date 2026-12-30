// The arrow keys go on from a select's value, however its list was opened.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => KeycapApp(home: home),
  select: (options, value, onChanged) => KeycapSelect<String>(
    items: [
      for (final o in options) KeycapSelectItem(value: o, label: Text(o)),
    ],
    value: value,
    onChanged: onChanged,
  ),
);
