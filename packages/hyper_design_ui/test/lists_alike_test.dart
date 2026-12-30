// The lists that open from a field mark their rows alike.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() => testSelectBesideCombobox(
  app: (brightness, home) => HyperApp(
    debugShowCheckedModeBanner: false,
    brightness: brightness,
    home: home,
  ),
  select: (options, value) => HyperSelect<String>(
    items: [
      for (final option in options)
        HyperSelectItem(value: option, label: option),
    ],
    value: value,
    onChanged: (_) {},
  ),
  combobox: (options, value) => HyperCombobox<String>(
    options: options,
    displayStringForOption: (option) => option,
    value: value,
    onSelected: (_) {},
  ),
  tagInput: (options) => HyperTagInput<String>(
    options: options,
    displayStringForOption: (option) => option,
    values: const [],
    onChanged: (_) {},
  ),
  menu: (actions) => HyperMenu(
    entries: [
      for (final action in actions)
        HyperMenuEntry(label: action, onPressed: () {}),
    ],
    builder: (context, anchor) =>
        HyperButton(onPressed: anchor.toggle, child: const Text('Actions')),
  ),
  palette: (context, commands) => showHyperCommandPalette(
    context,
    commands: [
      for (final command in commands)
        HyperCommand(label: command, onPressed: () {}),
    ],
  ),
);
