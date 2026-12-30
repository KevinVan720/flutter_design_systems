// The arrow keys go on from a select's value, however its list was opened.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => ApplianceApp(home: home),
  select: (options, value, onChanged) => ApplianceSelect<String>(
    items: [
      for (final o in options) ApplianceSelectItem(value: o, label: Text(o)),
    ],
    value: value,
    onChanged: onChanged,
  ),
);
