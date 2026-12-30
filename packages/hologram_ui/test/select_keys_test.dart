// The arrow keys go on from a select's value, however its list was opened.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => HologramApp(home: home),
  select: (options, value, onChanged) => HologramSelect<String>(
    items: [for (final o in options) HologramSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
