# Command palette: `showAuroraCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`AuroraMenuBar`](menu-bar.md) for showing which commands there are.
- [`AuroraSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showAuroraCommandPalette(context, …)` gives `Future<void>`: Opens an `AuroraCommandPalette` above the page.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<AuroraCommand> commands`: The commands. Each `AuroraCommand` has a label and `onPressed`, and can have a group, keywords and a shortcut.
- `String? hintText`: The hint in the search field.

## Its pieces

`AuroraCommand(…)`

- `required String label`: Its label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: The icon before its label.
- `String? group`: The title of the group it is in.
- `List<String> keywords = const []`: Other words that find it.
- `String? shortcut`: Its keyboard shortcut, shown at the end of the row.

Used with it: [`AuroraButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraButton(
        onPressed: () => showAuroraCommandPalette(
          context,
          commands: [
            AuroraCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            AuroraCommand(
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
