// The arrow keys go on from a select's value, however its list was opened.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => ClayApp(home: home),
  select: (options, value, onChanged) => ClaySelect<String>(
    items: [for (final o in options) ClaySelectItem(value: o, label: Text(o))],
    value: value,
    onChanged: onChanged,
  ),
);
