// The arrow keys go on from a select's value, however its list was opened.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => GlossApp(home: home),
  select: (options, value, onChanged) => GlossSelect<String>(
    items: [for (final o in options) GlossSelectItem(value: o, label: Text(o))],
    value: value,
    onChanged: onChanged,
  ),
);
