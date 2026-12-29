# Menu bar: `SpectrumMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`SpectrumMenu`](menu.md) for the commands of one thing.
- [`SpectrumToolbar`](toolbar.md) for the few tools people need all the time.
- [`showSpectrumCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`SpectrumMenuBar(…)`

- `required List<SpectrumMenuEntry> menus`: The menus. Each is a `SpectrumMenuEntry` whose `children` are its items; an item can have a `shortcut` or `isDestructiveAction`.
- `String? semanticLabel`: The name of the bar, for a screen reader.

## Its pieces

`SpectrumMenuEntry(…)`

- `required String label`: The item's name: what the item builder paints when `labelWidget` is null, and what type-ahead matches.
- `String? description`: A line under the label that says more.
- `Widget? leading`: What the item builder paints before the label (an icon); null: none.
- `String? shortcut`: Its key, for the item builder to show ("Ctrl+S").
- `bool? checked`: Its check, for an item that toggles; null: none.
- `List<RawMenuEntry>? children`: Its submenu's items; null: it is a command.
- `bool isDestructiveAction = false`: Whether it destroys something (Delete, Remove): the design system paints it in its destructive tone, as Cupertino's context menu and dialog actions paint theirs.
- `VoidCallback? onPressed`: Runs it, after its menus closed.
- `bool closesMenu = true`: Whether the menu closes as the action is chosen.

`SpectrumMenuEntry.header(…)`: The name of the actions under it. Without `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.

`SpectrumMenuEntry.divider(…)`: A line between two groups of actions. Without `label`, `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumMenuBar(
          menus: [
            SpectrumMenuEntry(
              label: 'Edit',
              children: [
                SpectrumMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                SpectrumMenuEntry(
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
