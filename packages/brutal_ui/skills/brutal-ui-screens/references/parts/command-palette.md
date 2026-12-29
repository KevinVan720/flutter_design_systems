# Command palette: `BrutalCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`BrutalMenuBar`](menu-bar.md) for showing which commands there are.
- [`BrutalSearchField`](search-field.md) for finding an item in a list.

## How it is made

`BrutalCommandPalette(…)`

- `required List<BrutalCommand> commands`: Searchable action names and callbacks.
- `ValueChanged<BrutalCommand>? onSelected`: Takes the command chosen; null runs its own `onPressed`.
- `String? hintText`: Prompt in the search field.
- `String? emptyText`: What the list says when nothing matches; null says the reader's word (`RawWidgetsLocalizations.noResultsLabel`, "No results").
- `bool autofocus = false`

## Its pieces

`BrutalCommand(…)`

- `required String label`: Its text.
- `required VoidCallback? onPressed`: What it does; null shows it disabled.
- `String? group`: The heading it stands under.
- `Widget? icon`: A glyph before the text.
- `String? shortcut`: Its keys, shown at the row's end.
- `List<String> keywords = const []`: Other words that find it.

Used with it: [`BrutalButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalButton(
        child: Text('Commands'),
        onPressed: () => showBrutalCommandPalette(
          context,
          commands: [
            BrutalCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            BrutalCommand(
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
