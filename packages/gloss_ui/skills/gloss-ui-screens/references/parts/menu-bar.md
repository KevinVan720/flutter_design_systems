# Menu bar: `GlossMenuBar`

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [`GlossMenu`](menu.md) for the commands of one thing.
- [`GlossButtonGroup`](toolbar.md) for the few tools people need all the time.
- [`GlossCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`GlossMenuBar(…)`

- `required List<GlossMenuBarMenu> menus`: Top-level menus and their ordered commands.

## Its pieces

`GlossMenuBarMenu(label, items, …)`

- `Widget label`: What the bar says.
- `List<GlossMenuItem> items`: Its rows.
- `String? semanticLabel`: Spoken name for content that has no plain text.

`GlossMenuItem(…)`

- `required Widget label`: What the row says.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `Widget? leading`: Custom leading adornment.
- `required VoidCallback? onPressed`: What it does; the menu closes first.
- `Widget? icon`: Its glyph, before its text: an `Icon` (sized and coloured by the row), an SVG, a painted mark.
- `bool? checked`: Whether it is the choice in force: its text in jade with a tick at its end, as a select's chosen row, and a screen reader says so.
- `String? shortcut`: The keys that do it too, written at the row's end (⌘D).
- `bool isDestructiveAction = false`: Whether it destroys something: its text takes the danger text colour.

## Run an editing command

Open Edit and choose Mark reviewed. Reopen Edit and choose Clear review to restore the draft.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossMenuBar(
          menus: [
            GlossMenuBarMenu(Text('Edit'), [
              GlossMenuItem(
                label: Text('Mark reviewed'),
                onPressed: () => setState(() => reviewed = true),
              ),
              GlossMenuItem(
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
