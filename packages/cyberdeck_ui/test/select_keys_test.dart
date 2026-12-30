// The arrow keys go on from a select's value, however its list was opened.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => CyberdeckApp(home: home),
  select: (options, value, onChanged) => CyberdeckSelect<String>(
    items: [
      for (final o in options) CyberdeckSelectItem(value: o, label: Text(o)),
    ],
    value: value,
    onChanged: onChanged,
  ),
);
