# Menu bar: `ClayMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`ClayMenu`](menu.md) for the commands of one thing.
- [`ClayButtonGroup`](toolbar.md) for the few tools people need all the time.
- [`ClayCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`ClayMenuBar(…)`

- `required List<ClayMenuBarMenu> menus`: The menus, in order.

## Its pieces

`ClayMenuBarMenu(…)`

- `required String label`: Its name on the bar.
- `required List<ClayMenuItem> items`: What it holds.

`ClayMenuItem(…)`

- `required Widget label`: Its text.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `Widget? icon`: Its glyph, before the text: an `Icon` or any widget.
- `bool? checked`: Whether it is the choice in force: its text in the accent's colour with a check at the row's end, as a select's chosen item, and a screen reader says so.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘D).
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger text colour.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayMenuBar(
          menus: [
            ClayMenuBarMenu(
              label: 'Edit',
              items: [
                ClayMenuItem(
                  label: Text('Mark reviewed'),
                  onPressed: () => setState(() => reviewed = true),
                ),
                ClayMenuItem(
                  label: Text('Clear review'),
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
