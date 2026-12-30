// The arrow keys go on from a select's value, however its list was opened.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => CarbonApp(home: home),
  select: (options, value, onChanged) => CarbonSelect<String>(
    items: [for (final o in options) CarbonSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
