# Menu bar: `BrutalMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`BrutalMenu`](menu.md) for the commands of one thing.
- [`BrutalButtonGroup`](toolbar.md) for the few tools people need all the time.
- [`BrutalCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`BrutalMenuBar(…)`

- `required List<BrutalMenuBarMenu> menus`: Top-level menus and their ordered commands.

## Its pieces

`BrutalMenuBarMenu(label, items)`

- `String label`: Its name on the bar.
- `List<BrutalMenuItem> items`: Its commands.

`BrutalMenuItem(…)`

- `required Widget label`: The text.
- `required VoidCallback? onPressed`: What choosing it does; null disables it.
- `Widget? icon`: A glyph before the text.
- `bool? checked`: Whether it is the choice in force, in a menu, a context menu or a menu bar: its text bold with a square mark at the row's end, as a select's chosen item, and a screen reader says so.
- `String? shortcut`: The keys that run it, shown at the row's end as written (`⌘S`); see `activator`.
- `MenuSerializableShortcut? activator`: The shortcut that runs it, shown at the row's end in the platform's order and the reader's words when there is no `shortcut` (ui_core's `rawShortcutLabel`: `⌘S` on a Mac, `Ctrl+S` elsewhere).
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger colour.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalMenuBar(
          menus: [
            BrutalMenuBarMenu('Edit', [
              BrutalMenuItem(
                label: Text('Mark reviewed'),
                onPressed: () => setState(() => reviewed = true),
              ),
              BrutalMenuItem(
                label: Text('Clear review'),
                onPressed: () => setState(() => reviewed = false),
              ),
            ]),
          ],
        ),
        const SizedBox(height: 12),
        Text(reviewed ? 'Reviewed' : 'Draft'),
      ],
    ),
  );
}
```
