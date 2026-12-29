# Menu bar: `LacquerMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`LacquerMenu`](menu.md) for the commands of one thing.
- [`LacquerToolbar`](toolbar.md) for the few tools people need all the time.
- [`LacquerCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`LacquerMenuBar(…)`

- `required List<LacquerMenuBarMenu> menus`: The menus, in order.
- `String? semanticLabel`: What a screen reader calls the bar.

## Its pieces

`LacquerMenuBarMenu(…)`

- `required Widget label`: Its name on the bar: a `Text` is what a screen reader says and the arrows' letters find; any other widget speaks for itself.
- `required List<LacquerMenuItem> items`: What it holds.

`LacquerMenuItem(…)`

- `required Widget label`: Its text.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `Widget? icon`: Its glyph, before the text.
- `bool? checked`: Whether it is the choice in force: its text heavier with a brass check at the row's end, as a select's chosen item, and a screen reader says so.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘D), after the text.
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger text colour.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerMenuBar(
          menus: [
            LacquerMenuBarMenu(
              label: Text('Edit'),
              items: [
                LacquerMenuItem(
                  label: Text('Mark reviewed'),
                  onPressed: () => setState(() => reviewed = true),
                ),
                LacquerMenuItem(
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
