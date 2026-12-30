// The arrow keys go on from a select's value, however its list was opened.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => HyperApp(home: home),
  select: (options, value, onChanged) => HyperSelect<String>(
    items: [for (final o in options) HyperSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
