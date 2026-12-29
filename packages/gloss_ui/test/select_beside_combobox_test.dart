// A combobox's open list marks its value, the pointer's row and the keys' as a select's does.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => GlossApp(brightness: brightness, home: home),
    select: (options, value) => GlossSelect<String>(
      items: [
        for (final o in options) GlossSelectItem(value: o, label: Text(o)),
      ],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => GlossCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => GlossTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
    menu: (actions) => GlossMenu(
      items: [
        for (final a in actions)
          GlossMenuItem(label: Text(a), onPressed: () {}),
      ],
      builder: (context, toggle, open) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: const SizedBox(width: 120, height: 40),
      ),
    ),
    palette: (context, commands) => showGlossCommandPalette(
      context,
      commands: [
        for (final c in commands)
          GlossCommand(label: Text(c), onPressed: () {}),
      ],
    ),
  );
}
