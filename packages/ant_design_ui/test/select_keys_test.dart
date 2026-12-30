// The arrow keys go on from a select's value, however its list was opened.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => AntApp(home: home),
  select: (options, value, onChanged) => AntSelect<String>(
    options: [for (final o in options) AntSelectOption(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
