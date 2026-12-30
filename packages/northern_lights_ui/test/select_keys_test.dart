// The arrow keys go on from a select's value, however its list was opened.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => AuroraApp(home: home),
  select: (options, value, onChanged) => AuroraSelect<String>(
    items: [for (final o in options) AuroraSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
