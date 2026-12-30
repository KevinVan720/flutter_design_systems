// A combobox's open list marks its value, the pointer's row and the keys' as a select's does.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) =>
        StreamlineApp(brightness: brightness, home: home),
    select: (options, value) => StreamlineSelect<String>(
      items: [
        for (final o in options) StreamlineSelectItem(value: o, label: o),
      ],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => StreamlineCombobox<String>(
      options: options,
      displayStringForOption: (o) => o,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => StreamlineTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
    menu: (actions) => StreamlineMenu(
      entries: [
        for (final a in actions)
          StreamlineMenuEntry(label: a, onPressed: () {}),
      ],
      builder: (context, anchor) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: anchor.toggle,
        child: const SizedBox(width: 120, height: 40),
      ),
    ),
    palette: (context, commands) => showStreamlineCommandPalette(
      context,
      commands: [
        for (final c in commands) StreamlineCommand(label: c, onPressed: () {}),
      ],
    ),
  );
}
