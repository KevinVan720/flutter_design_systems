# Command palette: `showBacklitCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`BacklitMenuBar`](menu-bar.md) for showing which commands there are.
- [`BacklitSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showBacklitCommandPalette(context, …)` gives `Future<void>`: Opens a `BacklitCommandPalette` over the page, above the on-screen keyboard.

- `BuildContext context`: A context under the app's navigator.
- `required List<BacklitCommand> commands`: The commands: each a `BacklitCommand` with a label and `onPressed`, an optional group, keywords and shortcut.
- `String? hintText`: The field's hint.

## Its pieces

`BacklitCommand(…)`

- `required String label`: Its words.
- `required VoidCallback? onPressed`: What it does; null turns it off.
- `Widget? icon`: An icon before its words.
- `String? group`: The heading it stands under.
- `List<String> keywords = const []`: Other words that find it.
- `String? shortcut`: The keys that do the same, shown at the row's end.

Used with it: [`BacklitButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitButton(
        onPressed: () => showBacklitCommandPalette(
          context,
          commands: [
            BacklitCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            BacklitCommand(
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
