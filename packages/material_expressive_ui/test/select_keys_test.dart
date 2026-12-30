// The arrow keys go on from a select's value, however its list was opened.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => ExpressiveApp(home: home),
  select: (options, value, onChanged) => ExpressiveSelect<String>(
    options: [for (final o in options) ExpressiveSelectOption(o, o)],
    value: value,
    onChanged: onChanged,
  ),
);
