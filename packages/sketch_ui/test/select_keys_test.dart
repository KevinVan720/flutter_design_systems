// The arrow keys go on from a select's value, however its list was opened.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => SketchApp(home: home),
  select: (options, value, onChanged) => SketchSelect<String>(
    items: [for (final o in options) SketchSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
