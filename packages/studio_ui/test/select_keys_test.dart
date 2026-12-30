// The arrow keys go on from a select's value, however its list was opened.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => StudioApp(home: home),
  select: (options, value, onChanged) => StudioSelect<String>(
    items: [for (final o in options) StudioSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
