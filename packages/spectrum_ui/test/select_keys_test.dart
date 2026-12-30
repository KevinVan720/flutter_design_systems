// The arrow keys go on from a select's value, however its list was opened.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => SpectrumApp(home: home),
  select: (options, value, onChanged) => SpectrumPicker<String>(
    labelText: 'Fruit',
    items: [for (final o in options) SpectrumPickerItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
