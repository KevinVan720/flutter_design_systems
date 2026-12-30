// The arrow keys go on from a select's value, however its list was opened.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => NeumorphicApp(home: home),
  select: (options, value, onChanged) => NeumorphicSelect<String>(
    options: [for (final o in options) NeumorphicMenuItem(o, label: Text(o))],
    value: value,
    onChanged: onChanged,
  ),
);
