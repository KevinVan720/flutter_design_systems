# Command palette: `showAntCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`AntMenuBar`](menu-bar.md) for showing which commands there are.
- [`AntSearch`](search-field.md) for finding an item in a list.

## How it is made

`showAntCommandPalette(…)` gives `Future<void>`: Shows an `AntCommandPalette` of `commands` and does the one chosen.

- `required BuildContext context`: The context of the page it opens over.
- `required List<AntCommand> commands`: What can be found and run, each an `AntCommand`.
- `String? hintText`: Words in the empty field.

## Its pieces

`AntCommand(…)`

- `required String label`: Its name.
- `required VoidCallback? onPressed`: Does it; null turns it off.
- `Widget? icon`: A sign before the name.
- `String? group`: The heading it stands under.
- `List<String> keywords = const []`: Other words it is found by.
- `String? shortcut`: The keys that do the same, to read beside it.

Used with it: [`AntButton`](icon-button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntButton(
        onPressed: () => showAntCommandPalette(
          context: context,
          commands: [
            AntCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            AntCommand(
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
