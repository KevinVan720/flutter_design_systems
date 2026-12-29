// A combobox's open list marks its value, the pointer's row and the keys' as a select's does.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => CyberdeckApp(brightness: brightness, home: home),
    select: (options, value) => CyberdeckSelect<String>(
      items: [
        for (final o in options) CyberdeckSelectItem(value: o, label: Text(o)),
      ],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => CyberdeckCombobox<String>(
      options: options,
      value: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => CyberdeckTagInput<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
    menu: (actions) => CyberdeckMenu(
      items: [
        for (final a in actions)
          CyberdeckMenuItem(label: Text(a), onPressed: () {}),
      ],
      anchorBuilder: (context, anchor) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: anchor.toggle,
        child: const SizedBox(width: 120, height: 40),
      ),
    ),
    palette: (context, commands) => showCyberdeckCommandPalette(
      context: context,
      commands: [
        for (final c in commands) RawCommand(label: c, onPressed: () {}),
      ],
    ),
  );
}
