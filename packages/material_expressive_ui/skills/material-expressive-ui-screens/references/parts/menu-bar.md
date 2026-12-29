# Menu bar: `ExpressiveMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`ExpressiveMenu`](menu.md) for the commands of one thing.
- [`ExpressiveFloatingToolbar`](toolbar.md) for the few tools people need all the time.

## How it is made

`ExpressiveMenuBar(…)`

- `required List<ExpressiveMenuBarEntry> menus`: Top-level menus and their ordered commands.

## Its pieces

`ExpressiveMenuBarEntry(label, …)`

- `String label`: What it says.
- `VoidCallback? onPressed`: What choosing it does.
- `List<ExpressiveMenuBarEntry>? children`: Its menu's entries: a menu on the bar, or a submenu.
- `String? shortcut`: Its shortcut, after it (`Ctrl S`).
- `bool? checked`: A check item's state; null for a plain item.
- `bool isDestructiveAction = false`: Whether it destroys something (Delete, Remove): its label and icons take the `error` role, as an `ExpressiveMenuItem`'s do.

`ExpressiveMenuBarEntry.divider(…)`: A hairline between groups of items. Without `label`, `onPressed`, `children`, `shortcut`, `checked`, `isDestructiveAction`.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveMenuBar(
          menus: [
            ExpressiveMenuBarEntry(
              'Edit',
              children: [
                ExpressiveMenuBarEntry(
                  'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                ExpressiveMenuBarEntry(
                  'Clear review',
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
