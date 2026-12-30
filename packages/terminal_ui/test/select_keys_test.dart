// The arrow keys go on from a select's value, however its list was opened.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => TermApp(home: home),
  select: (options, value, onChanged) => TermSelect<String>(
    items: [for (final o in options) TermSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
