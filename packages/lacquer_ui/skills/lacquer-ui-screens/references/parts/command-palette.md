# Command palette: `LacquerCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`LacquerMenuBar`](menu-bar.md) for showing which commands there are.
- [`LacquerSearchField`](search-field.md) for finding an item in a list.

## How it is made

`LacquerCommandPalette(…)`

- `required List<LacquerCommand> commands`: The commands it searches.
- `ValueChanged<LacquerCommand>? onSelected`: A command run (after its own `LacquerCommand.onPressed`).
- `String? hintText`: What the empty field says; null: "Search".
- `Widget? empty`: The widget shown when there are no results.
- `bool autofocus = false`: Whether the field takes the focus once built.

## Its pieces

`LacquerCommand(…)`

- `required Widget label`: Its name: a `Text`'s text is what typing finds it by and what a screen reader says; any other widget is found by `keywords` alone.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `String? group`: The heading it is listed under.
- `Widget? icon`: Its glyph.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘N).
- `List<String> keywords = const []`: Other text it is found by.

Used with it: [`LacquerButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerButton(
        onPressed: () => showLacquerCommandPalette(
          context,
          commands: [
            LacquerCommand(
              label: Text('Review note'),
              onPressed: () => setState(() => reviewed = true),
            ),
            LacquerCommand(
              label: Text('Reset note'),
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
