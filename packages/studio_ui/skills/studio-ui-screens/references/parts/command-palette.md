# Command palette: `StudioCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`StudioMenuBar`](menu-bar.md) for showing which commands there are.
- [`StudioSearchField`](search-field.md) for finding an item in a list.

## How it is made

`StudioCommandPalette(…)`

- `required List<StudioCommand> commands`: Searchable action names and callbacks.
- `ValueChanged<StudioCommand>? onSelected`: Called with the command taken.
- `String? hint`: Prompt in the search field.
- `String? emptyText`: What the list says when nothing matches; when null, the localized `StudioLocalizations.commandPaletteEmptyLabel` ("No commands match").
- `bool autofocus = false`

## Its pieces

`StudioCommand(…)`

- `required String label`: Its text.
- `required VoidCallback? onPressed`: What it does; null disables it.
- `String? group`: The heading it lists under.
- `Widget? icon`: A glyph before its text.
- `String? shortcut`: The keys that do it too.
- `List<String> keywords = const []`: Other text that find it.

Used with it: [`StudioButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioButton(
        Text('Commands'),
        onPressed: () => showStudioCommandPalette(
          context,
          commands: [
            StudioCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            StudioCommand(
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
