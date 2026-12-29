# Menu bar: `HologramMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`HologramMenu`](menu.md) for the commands of one thing.
- [`HologramToolbar`](toolbar.md) for the few tools people need all the time.
- [`showHologramCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`HologramMenuBar(…)`

- `required List<HologramMenuBarMenu> menus`: The menus: `HologramMenuBarMenu`s, each a name and its `HologramMenuBarItem`s.
- `String? semanticLabel`: What a screen reader calls the bar.

## Its pieces

`HologramMenuBarItem(…)`

- `required String label`: Its name.
- `VoidCallback? onPressed`: What it does; null disables it.
- `String? shortcut`: Its shortcut's label, shown at the row's end.
- `bool? checked`: Whether it is on, for a command that toggles; null for one that doesn't.
- `Widget? leading`: A glyph before its name.
- `bool isDestructiveAction = false`: Whether it destroys something: its words in the danger light.

`HologramMenuBarItem.divider(…)`: A rule between groups of commands. Without `label`, `onPressed`, `shortcut`, `checked`, `leading`, `isDestructiveAction`.

`HologramMenuBarMenu(…)`

- `required String label`: Its name on the bar.
- `required List<HologramMenuBarItem> items`: Its commands.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramMenuBar(
          menus: [
            HologramMenuBarMenu(
              label: 'Edit',
              items: [
                HologramMenuBarItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                HologramMenuBarItem(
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
