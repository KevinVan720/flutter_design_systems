// A combobox's open list marks its value, the pointer's row and the keys' as a select's does.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => CarbonApp(brightness: brightness, home: home),
    // The outline is the keys', the fill the pointer's, as in Carbon's own.
    keysApart: true,
    select: (options, value) => CarbonSelect<String>(
      items: [for (final o in options) CarbonSelectItem(value: o, label: o)],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => CarbonCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => CarbonTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
    palette: (context, commands) => showCarbonCommandPalette(
      context,
      commands: [
        for (final c in commands) CarbonCommand(label: c, onPressed: () {}),
      ],
    ),
  );
}
