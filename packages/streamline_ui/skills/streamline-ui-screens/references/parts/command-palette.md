# Command palette: `showStreamlineCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`StreamlineMenuBar`](menu-bar.md) for showing which commands there are.
- [`StreamlineSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showStreamlineCommandPalette(context, …)` gives `Future<void>`: Shows a `StreamlineCommandPalette` with `commands` near the top of the page.

- `BuildContext context`: A context under the app's navigator.
- `required List<StreamlineCommand> commands`: The commands: each a `StreamlineCommand` with a label and `onPressed`, an optional group, keywords and shortcut.
- `String? hintText`: The field's hint.

## Its pieces

`StreamlineCommand(…)`

- `required String label`: Its text, which the search finds.
- `VoidCallback? onPressed`: Called when chosen; null disables it.
- `Widget? icon`: An icon before the text.
- `String? group`: The heading it is listed under.
- `List<String> keywords = const []`: Other words the search finds it by.
- `String? shortcut`: A keyboard shortcut after the text.

Used with it: [`StreamlineButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineButton(
        onPressed: () => showStreamlineCommandPalette(
          context,
          commands: [
            StreamlineCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            StreamlineCommand(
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
