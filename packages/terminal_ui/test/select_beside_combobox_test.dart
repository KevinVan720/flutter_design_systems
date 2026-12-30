// A combobox's open list marks its value, the pointer's row and the keys' as a select's does.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => TermApp(brightness: brightness, home: home),
    select: (options, value) => TermSelect<String>(
      items: [for (final o in options) TermSelectItem(value: o, label: o)],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => TermCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => TermTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
    menu: (actions) => TermMenu(
      items: [
        for (final a in actions) TermMenuItem(label: Text(a), onPressed: () {}),
      ],
      anchorBuilder: (context, anchor) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: anchor.toggle,
        child: const SizedBox(width: 120, height: 40),
      ),
    ),
    palette: (context, commands) => showTermCommandPalette(
      context: context,
      commands: [
        for (final c in commands) RawCommand(label: c, onPressed: () {}),
      ],
    ),
  );
}
