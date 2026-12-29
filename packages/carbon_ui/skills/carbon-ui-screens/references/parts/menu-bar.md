# Menu bar: `CarbonMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`CarbonMenu`](menu.md) for the commands of one thing.
- [`CarbonToolbar`](toolbar.md) for the few tools people need all the time.
- [`CarbonCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`CarbonMenuBar(…)`

- `required List<CarbonMenuBarMenu> menus`: The menus, in order.
- `String? semanticLabel`: What a screen reader calls the bar.
- `CarbonStyle? menuStyle`: Overrides for the menus it opens, over `CarbonThemeData.menuStyle`, as `CarbonMenu.style` reads them.

## Its pieces

`CarbonMenuBarMenu(…)`

- `required String label`: Its name on the bar.
- `required List<CarbonMenuItem> items`: What it holds.

`CarbonMenuItem(…)`

- `required String label`: Its text.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `Widget? icon`: Its glyph, before the text.
- `bool? checked`: Whether it is the choice in force: a checkmark at its start, where every row of a menu with choices keeps a column for it, and a screen reader says so.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘D), after the text.
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger text colour.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonMenuBar(
          menus: [
            CarbonMenuBarMenu(
              label: 'Edit',
              items: [
                CarbonMenuItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                CarbonMenuItem(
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
