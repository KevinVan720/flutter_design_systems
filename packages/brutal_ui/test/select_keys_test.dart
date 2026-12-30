// The arrow keys go on from a select's value, however its list was opened.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => BrutalApp(home: home),
  select: (options, value, onChanged) => BrutalSelect<String>(
    items: [
      for (final o in options) BrutalSelectItem(value: o, label: Text(o)),
    ],
    value: value,
    onChanged: onChanged,
  ),
);
