# Command palette: `ApplianceCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`ApplianceMenuBar`](menu-bar.md) for showing which commands there are.
- [`ApplianceSearchField`](search-field.md) for finding an item in a list.

## How it is made

`ApplianceCommandPalette(…)`

- `required List<RawCommand> commands`: Searchable action names and callbacks.
- `ValueChanged<RawCommand>? onSelected`: Takes the command chosen; null runs its own `RawCommand.onPressed`.
- `String? hintText`: Prompt in the search field.
- `String? emptyLabel`: What the list says when nothing matches; null reads the reader's words ("No results").
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `double maxHeight = 320`: The list's greatest height before it scrolls.

Used with it: [`ApplianceButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceButton(
        child: Text('Commands'),
        onPressed: () => showApplianceCommandPalette(
          context: context,
          commands: [
            RawCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            RawCommand(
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
