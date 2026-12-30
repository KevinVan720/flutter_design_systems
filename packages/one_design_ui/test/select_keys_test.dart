// The arrow keys go on from a select's value, however its list was opened.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => OneApp(home: home),
  select: (options, value, onChanged) => OneSelect<String>(
    items: [for (final o in options) OneSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
