# Menu bar: `StudioMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`StudioMenu`](menu.md) for the commands of one thing.
- [`StudioToolbar`](toolbar.md) for the few tools people need all the time.
- [`StudioCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`StudioMenuBar(…)`

- `required List<StudioMenuBarMenu> menus`: Top-level menus and their ordered commands.

## Its pieces

`StudioMenuBarMenu(label, items, …)`

- `Widget label`: Its title in the bar: a `Text`, or your own widget.
- `List<StudioMenuItem> items`: Its actions.
- `String? semanticLabel`: What a screen reader says and typing finds; null: the text of `label`.

`StudioMenuItem(…)`

- `required Widget label`: Its words: a `Text`, or your own widget.
- `required VoidCallback? onPressed`: What it does; null disables it.
- `Widget? icon`: A glyph before its text.
- `String? semanticLabel`: What a screen reader says and typing finds; null: the text of `label`.
- `bool? checked`: Whether it is the choice in force: a lamp at the row's end, lit where it is and dark where it is not, as in a select's list, and a screen reader says so.
- `String? shortcut`: The keys that do it too, printed at its end (`⌘ R`).
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger colour.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioMenuBar(
          menus: [
            StudioMenuBarMenu(Text('Edit'), [
              StudioMenuItem(
                label: Text('Mark reviewed'),
                onPressed: () => setState(() => reviewed = true),
              ),
              StudioMenuItem(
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
