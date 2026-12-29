// A combobox's open list marks its value, the pointer's row and the keys' as a select's does.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => CivicApp(brightness: brightness, home: home),
    select: (options, value) => CivicSelect<String>(
      items: [for (final o in options) CivicSelectItem(value: o, label: o)],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => CivicCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => CivicMultiSelect<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
    menu: (actions) => CivicMenu<String>(
      items: [for (final a in actions) CivicMenuItem(value: a, label: a)],
      onSelected: (_) {},
      builder: (context, anchor) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: anchor.toggle,
        child: const SizedBox(width: 120, height: 40),
      ),
    ),
    palette: (context, commands) => showCivicCommandPalette(
      context: context,
      commands: [
        for (final c in commands) RawCommand(label: c, onPressed: () {}),
      ],
    ),
  );
}
