// A combobox's open list marks its value, the pointer's row and the keys' as a select's does.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

void main() {
  testSelectBesideCombobox(
    app: (brightness, home) => Fluent2App(brightness: brightness, home: home),
    keysApart: true,
    select: (options, value) => Fluent2Select<String>(
      options: [for (final o in options) Fluent2Option(o, o)],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => Fluent2Combobox<String>(
      options: [for (final o in options) Fluent2Option(o, o)],
      value: value,
      onChanged: (_) {},
    ),
    tagInput: (options) => Fluent2MultiSelect<String>(
      options: [for (final o in options) Fluent2Option(o, o)],
      selected: const [],
      onChanged: (_) {},
    ),
    menu: (actions) => Builder(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Fluent2Menu.show(
          context,
          items: [for (final a in actions) Fluent2MenuItem(a, a)],
        ),
        child: const SizedBox(width: 120, height: 40),
      ),
    ),
  );
}
