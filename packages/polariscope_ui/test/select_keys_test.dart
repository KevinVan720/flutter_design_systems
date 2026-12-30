// The arrow keys go on from a select's value, however its list was opened.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => PolariscopeApp(home: home),
  select: (options, value, onChanged) => PolariscopeSelect<String>(
    items: [for (final o in options) PolariscopeSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
