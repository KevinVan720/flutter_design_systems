# Menu bar: `PolariscopeMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`PolariscopeMenu`](menu.md) for the commands of one thing.
- [`PolariscopeToolbar`](toolbar.md) for the few tools people need all the time.
- [`showPolariscopeCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`PolariscopeMenuBar(…)`

- `required List<PolariscopeMenuEntry> menus`: The bar's menus: each a `PolariscopeMenuEntry` whose `children` are its items.
- `String? semanticLabel`: Names the bar for a screen reader.

## Its pieces

`PolariscopeMenuEntry(…)`

- `required String label`: Its words.
- `Widget? labelWidget`: What it draws in place of `label`, which stays its name; null: `label`.
- `VoidCallback? onPressed`: What it does; null with no `children` disables it.
- `List<PolariscopeMenuEntry>? children`: Its submenu.
- `Widget? icon`: An icon before the words.
- `bool? checked`: Whether it is the choice in force: a check at its end, and a screen reader says so.
- `String? shortcut`: The keys that do it too, as words (`Ctrl+S`).
- `bool isDestructiveAction = false`: Whether it destroys something.

`PolariscopeMenuEntry.divider(…)`: A line between groups of items. Without `label`, `labelWidget`, `onPressed`, `children`, `icon`, `checked`, `shortcut`, `isDestructiveAction`.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeMenuBar(
          menus: [
            PolariscopeMenuEntry(
              label: 'Edit',
              children: [
                PolariscopeMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                PolariscopeMenuEntry(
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
