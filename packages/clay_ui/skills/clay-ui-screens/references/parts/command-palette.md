# Command palette: `ClayCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`ClayMenuBar`](menu-bar.md) for showing which commands there are.
- [`ClaySearchField`](search-field.md) for finding an item in a list.

## How it is made

`ClayCommandPalette(…)`

- `required List<ClayCommand> commands`: The commands it searches.
- `ValueChanged<ClayCommand>? onSelected`: A command run (after its own `ClayCommand.onPressed`).
- `String? hintText`: What the empty field says; null: "Search".
- `String? emptyText`: What it says when nothing matches.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`ClayCommand(…)`

- `required String label`: Its name.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `String? group`: The heading it is listed under.
- `Widget? icon`: Its glyph: an `Icon` or any widget.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘N).
- `List<String> keywords = const []`: Other words it is found by.

Used with it: [`ClayButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayButton(
        child: Text('Commands'),
        onPressed: () => showClayCommandPalette(
          context,
          commands: [
            ClayCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            ClayCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
