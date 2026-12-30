// The arrow keys go on from a select's value, however its list was opened.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => LacquerApp(home: home),
  select: (options, value, onChanged) => LacquerSelect<String>(
    items: [
      for (final o in options) LacquerSelectItem(value: o, label: Text(o)),
    ],
    value: value,
    onChanged: onChanged,
  ),
);
