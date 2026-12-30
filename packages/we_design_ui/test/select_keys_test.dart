// The arrow keys go on from a select's value, however its list was opened.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => WeApp(home: home),
  select: (options, value, onChanged) => WeSelect<String>(
    items: [for (final o in options) WeSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
