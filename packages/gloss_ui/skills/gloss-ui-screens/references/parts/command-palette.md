# Command palette: `GlossCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`GlossMenuBar`](menu-bar.md) for showing which commands there are.
- [`GlossSearchField`](search-field.md) for finding an item in a list.

## How it is made

`GlossCommandPalette(…)`

- `required List<GlossCommand> commands`: Searchable action names and callbacks.
- `ValueChanged<GlossCommand>? onSelected`: Takes the chosen command; null runs its own onPressed.
- `String? hintText`: Prompt in the search field.
- `String? emptyText`: What it says when nothing matches; null: the platform's words.
- `bool autofocus = false`: Whether the well takes the focus once built.

## Its pieces

`GlossCommand(…)`

- `required Widget label`: What it says.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `required VoidCallback? onPressed`: What it does; null disables it.
- `String? group`: The heading it lists under.
- `Widget? icon`: Its glyph: an `Icon` (sized and coloured by the row), an SVG, a painted mark.
- `String? shortcut`: The keys that do it too.
- `List<String> keywords = const []`: More words it is found by.

Used with it: [`GlossButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossButton(
        child: Text('Commands'),
        onPressed: () => showGlossCommandPalette(
          context,
          commands: [
            GlossCommand(
              label: Text('Review note'),
              onPressed: () => setState(() => reviewed = true),
            ),
            GlossCommand(
              label: Text('Reset note'),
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
