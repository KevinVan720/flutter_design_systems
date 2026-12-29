# Command palette: `LedgerCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`LedgerSearchField`](search-field.md) for finding an item in a list.

## How it is made

`LedgerCommandPalette(…)`

- `required List<RawCommand> commands`: Searchable action names and callbacks.
- `ValueChanged<LedgerCommand>? onSelected`: Takes the chosen action; null runs its own.
- `String? hintText`: Prompt in the search field.
- `bool autofocus = false`

`LedgerCommandPalette.show(context, …)` gives `Future<void>`: Opens a `LedgerCommandPalette` of `commands` over the page on its raised paper, 560 wide at most; an action runs once the palette has closed.

- `BuildContext context`
- `required List<RawCommand> commands`: Searchable action names and callbacks.
- `String? hint`

Used with it: [`LedgerButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerButton(
        Text('Commands'),
        onPressed: () => LedgerCommandPalette.show(
          context,
          commands: [
            LedgerCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            LedgerCommand(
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
