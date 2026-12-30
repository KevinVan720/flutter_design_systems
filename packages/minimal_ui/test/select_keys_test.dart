// The arrow keys go on from a select's value, however its list was opened.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => MinimalApp(home: home),
  select: (options, value, onChanged) => MinimalSelect<String>(
    labelText: 'Fruit',
    options: [for (final o in options) MinimalSelectOption(o, o)],
    value: value,
    onChanged: onChanged,
  ),
);
