// The arrow keys go on from a select's value, however its list was opened.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => Fluent2App(home: home),
  select: (options, value, onChanged) => Fluent2Select<String>(
    options: [for (final o in options) Fluent2Option(o, o)],
    value: value,
    onChanged: onChanged,
  ),
);
