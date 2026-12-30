// The arrow keys go on from a select's value, however its list was opened.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => FrostedApp(home: home),
  select: (options, value, onChanged) => FrostedSelect<String>(
    labelText: 'Fruit',
    options: [for (final o in options) FrostedSelectOption(o, Text(o))],
    value: value,
    onChanged: onChanged,
  ),
);
