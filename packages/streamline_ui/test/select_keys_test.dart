// The arrow keys go on from a select's value, however its list was opened.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => StreamlineApp(home: home),
  select: (options, value, onChanged) => StreamlineSelect<String>(
    items: [for (final o in options) StreamlineSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
