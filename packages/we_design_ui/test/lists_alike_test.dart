// The lists that open from a field mark their rows alike.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() => testSelectBesideCombobox(
  app: (brightness, home) => WeApp(
    debugShowCheckedModeBanner: false,
    brightness: brightness,
    home: home,
  ),
  select: (options, value) => WeSelect<String>(
    items: [
      for (final option in options) WeSelectItem(value: option, label: option),
    ],
    value: value,
    onChanged: (_) {},
  ),
  combobox: (options, value) => WeCombobox<String>(
    options: options,
    displayStringForOption: (option) => option,
    value: value,
    onSelected: (_) {},
  ),
  tagInput: (options) => WeTagInput<String>(
    options: options,
    displayStringForOption: (option) => option,
    values: const [],
    onChanged: (_) {},
  ),
  menu: (actions) => WeMenu(
    entries: [
      for (final action in actions)
        WeMenuEntry(label: action, onPressed: () {}),
    ],
    builder: (context, anchor) =>
        WeButton(onPressed: anchor.toggle, child: const Text('Actions')),
  ),
  palette: (context, commands) => showWeCommandPalette(
    context,
    commands: [
      for (final command in commands)
        WeCommand(label: command, onPressed: () {}),
    ],
  ),
);
