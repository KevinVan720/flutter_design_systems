# Menu bar: `SketchMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`SketchMenu`](menu.md) for the commands of one thing.
- [`SketchToolbar`](toolbar.md) for the few tools people need all the time.
- [`SketchCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`SketchMenuBar(…)`

- `required List<SketchMenuBarMenu> menus`: The menus, in order.
- `String? semanticLabel`: What a screen reader calls the bar.
- `SketchStyle? menuStyle`: Overrides for the menus it opens, over `SketchThemeData.menuStyle`, as `SketchMenu.style` reads them.

## Its pieces

`SketchMenuBarMenu(…)`

- `required String label`: Its name on the bar.
- `required List<SketchMenuItem> items`: What it holds.

`SketchMenuItem(…)`

- `required String label`: Its text.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `Widget? icon`: Its glyph, before the text.
- `bool? checked`: Whether it is the choice in force: a tick at its end, and a screen reader says so.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘D), after the text.
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger colour.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class EditNote extends StatefulWidget {
  const EditNote({super.key});
  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SketchMenuBar(
          menus: [
            SketchMenuBarMenu(
              label: 'Edit',
              items: [
                SketchMenuItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                SketchMenuItem(
                  label: 'Clear review',
                  onPressed: () => setState(() => reviewed = false),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(reviewed ? 'Reviewed' : 'Draft'),
      ],
    ),
  );
}
```
