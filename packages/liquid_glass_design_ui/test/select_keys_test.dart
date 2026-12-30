// The arrow keys go on from a picker's value, however its menu was opened.
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => GlassApp(home: home),
  select: (options, value, onChanged) => GlassMenuPicker<String>(
    options: options,
    value: value,
    onChanged: onChanged,
  ),
);
