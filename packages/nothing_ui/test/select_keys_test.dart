// The arrow keys go on from a select's value, however its list was opened.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => NothingApp(home: home),
  select: (options, value, onChanged) => NothingSelect<String>(
    items: [for (final o in options) NothingSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
