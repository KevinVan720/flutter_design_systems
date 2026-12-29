# Command palette: `showHologramCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`HologramMenuBar`](menu-bar.md) for showing which commands there are.
- [`HologramSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showHologramCommandPalette(context, …)` gives `Future<void>`: Opens a `HologramCommandPalette` of `commands` over the page, on the dialog's scrim, materializing as a dialog does.

- `BuildContext context`: Where it opens.
- `required List<HologramCommand> commands`: The commands: `HologramCommand`s, each a name, a press, and keywords and a group to find it by.
- `String? hintText`: The search field's hint.
- `String? emptyText`: What it says when nothing matches.

## Its pieces

`HologramCommand(…)`

- `required String label`: Its name, what the search matches first.
- `VoidCallback? onPressed`: What it does; null disables it.
- `String? group`: The heading it sits under.
- `List<String> keywords = const []`: Other words the search matches.
- `String? shortcut`: Its shortcut's label, at the row's end.
- `Widget? icon`: A glyph before its name.

Used with it: [`HologramButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class FindCommand extends StatefulWidget {
  const FindCommand({super.key});

  @override
  State<FindCommand> createState() => _FindCommandState();
}

class _FindCommandState extends State<FindCommand> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      HologramButton(
        onPressed: () => showHologramCommandPalette(
          context,
          commands: [
            HologramCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            HologramCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
