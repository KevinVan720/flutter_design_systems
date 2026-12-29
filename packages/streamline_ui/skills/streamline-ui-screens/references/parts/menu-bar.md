# Menu bar: `StreamlineMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`StreamlineMenu`](menu.md) for the commands of one thing.
- [`StreamlineToolbar`](toolbar.md) for the few tools people need all the time.
- [`showStreamlineCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`StreamlineMenuBar(…)`

- `required List<StreamlineMenuEntry> menus`: The bar's menus: each a `StreamlineMenuEntry` whose `children` are its items.
- `String? semanticLabel`: Names the bar for a screen reader.

## Its pieces

`StreamlineMenuEntry(…)`

- `required String label`: Its words.
- `Widget? labelWidget`: Its words as a widget, such as a `StreamlineSwap` that changes while the menu is open; a screen reader hears `label`.
- `VoidCallback? onPressed`: Called when chosen; null turns it off.
- `Widget? icon`: An icon before the words.
- `bool? checked`: Whether it is the choice in force: a check at its end, and a screen reader says so.
- `String? shortcut`: A keyboard shortcut shown after the words.
- `bool isDestructiveAction = false`: Whether the action destroys something.
- `List<StreamlineMenuEntry>? children`: A submenu's entries, for a `StreamlineMenuBar` or a `StreamlineContextMenu`; a `StreamlineMenu` opens none.

`StreamlineMenuEntry.divider(…)`: A line between groups of entries. Without `label`, `labelWidget`, `onPressed`, `icon`, `checked`, `shortcut`, `isDestructiveAction`, `children`.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineMenuBar(
          menus: [
            StreamlineMenuEntry(
              label: 'Edit',
              children: [
                StreamlineMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                StreamlineMenuEntry(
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
