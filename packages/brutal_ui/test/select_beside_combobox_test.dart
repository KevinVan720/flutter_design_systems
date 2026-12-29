// A combobox's open list marks its value, the pointer's row and the keys' as a select's does.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => BrutalApp(brightness: brightness, home: home),
    select: (options, value) => BrutalSelect<String>(
      items: [
        for (final o in options) BrutalSelectItem(value: o, label: Text(o)),
      ],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => BrutalCombobox<String>(
      options: options,
      displayStringForOption: (o) => o,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => BrutalTagInput<String>(
      options: options,
      displayStringForOption: (o) => o,
      values: const [],
      onChanged: (_) {},
    ),
    menu: (actions) => BrutalMenu(
      items: [
        for (final a in actions)
          BrutalMenuItem(label: Text(a), onPressed: () {}),
      ],
      builder: (context, toggle, open) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: const SizedBox(width: 120, height: 40),
      ),
    ),
    palette: (context, commands) => showBrutalCommandPalette(
      context,
      commands: [
        for (final c in commands) BrutalCommand(label: c, onPressed: () {}),
      ],
    ),
  );
}
