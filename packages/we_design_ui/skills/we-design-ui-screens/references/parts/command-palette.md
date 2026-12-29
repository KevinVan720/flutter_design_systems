# Command palette: `showWeCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`WeMenuBar`](menu-bar.md) for showing which commands there are.
- [`WeSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showWeCommandPalette(context, …)` gives `Future<void>`: Opens a `WeCommandPalette` over the page, above the on-screen keyboard: over all of it on a phone.

- `BuildContext context`: A context under the app's navigator.
- `required List<WeCommand> commands`: The commands: each a `WeCommand` with a label and `onPressed`, an optional group, keywords and shortcut.
- `String? hintText`: The field's hint.

## Its pieces

`WeCommand(…)`

- `required String label`: Its words.
- `required VoidCallback? onPressed`: What it does; null turns it off.
- `Widget? icon`: An icon before its words.
- `String? group`: The heading it stands under.
- `List<String> keywords = const []`: Other words that find it.
- `String? shortcut`: The keys that do the same, shown at the row's end.

Used with it: [`WeButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeButton(
        onPressed: () => showWeCommandPalette(
          context,
          commands: [
            WeCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            WeCommand(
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
