# Command palette: `showCivicCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`CivicSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showCivicCommandPalette(…)` gives `Future<void>`: Opens a palette over the page that finds a page or an action of the service by its text: a text field (`labelText`: "Find a page or action" in English by default, the platform's search word in another language) over the `commands` that match what is typed, in their groups, each worded, its shortcut at its end.

- `required BuildContext context`: Where the palette is raised from.
- `required List<RawCommand> commands`: The pages and actions to find, each with its group and keywords to match.
- `String? labelText`: Names the search box.
- `String? hintText`: Shown in the empty search box.

Used with it: [`CivicButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:civic_ui/civic_ui.dart';

class FindCommand extends StatefulWidget {
  const FindCommand({super.key});
  @override
  State<FindCommand> createState() => _FindCommandState();
}

class _FindCommandState extends State<FindCommand> {
  String status = 'Draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicButton.secondary(
        expand: false,
        onPressed: () => showCivicCommandPalette(
          context: context,
          commands: [
            RawCommand(
              label: 'Review note',
              group: 'Note',
              onPressed: () => setState(() => status = 'Reviewed'),
            ),
            RawCommand(
              label: 'Reset note',
              group: 'Note',
              onPressed: () => setState(() => status = 'Draft'),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      Text('Note: $status'),
    ],
  );
}
```
