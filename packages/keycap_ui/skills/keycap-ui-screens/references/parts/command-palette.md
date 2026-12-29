# Command palette: `KeycapCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`KeycapMenuBar`](menu-bar.md) for showing which commands there are.
- [`KeycapSearchField`](search-field.md) for finding an item in a list.

## How it is made

`KeycapCommandPalette(…)`

- `required List<RawCommand> commands`: What can be run.
- `ValueChanged<RawCommand>? onSelected`: Called with the command run.
- `String? hintText`: What the empty field says; the kit's "Search" when null.
- `Widget? empty`: What the list says when nothing fits; Keycap's "No results" when null.
- `bool autofocus = false`: Whether the well takes focus when it first appears.
- `double maxHeight = 320`: The tallest the list stands.

Used with it: [`KeycapButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapButton(
        onPressed: () => showKeycapCommandPalette(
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
        child: const Text('Commands'),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
