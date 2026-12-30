// The arrow keys go on from a select's value, however its list was opened.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => CivicApp(home: home),
  select: (options, value, onChanged) => CivicSelect<String>(
    items: [for (final o in options) CivicSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
