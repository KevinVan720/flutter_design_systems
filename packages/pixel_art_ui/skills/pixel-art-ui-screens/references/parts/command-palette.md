# Command palette: `PixelCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`PixelMenuBar`](menu-bar.md) for showing which commands there are.
- [`PixelSearchField`](search-field.md) for finding an item in a list.

## How it is made

`PixelCommandPalette(…)`

- `required List<PixelCommand> commands`: What can be run.
- `ValueChanged<PixelCommand>? onSelected`: Called with the command chosen, over its own `PixelCommand.onPressed`.
- `String? hintText`: What the empty field says; the kit's "Search" when null.
- `String? emptyText`: What it says when nothing matches.
- `bool autofocus = false`: Whether the field takes the focus when the palette appears.

## Its pieces

`PixelCommand(…)`

- `required String label`: Its name.
- `required VoidCallback? onPressed`: Runs it; null turns it off.
- `String? group`: The heading it stands under.
- `Widget? icon`: A glyph before its name.
- `String? shortcut`: The keys that run it, written at its end.
- `List<String> keywords = const []`: More words a search finds it by.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelButton(
        onPressed: () => showPixelCommandPalette(
          context,
          commands: [
            PixelCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            PixelCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      const PixelGapY(6),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
