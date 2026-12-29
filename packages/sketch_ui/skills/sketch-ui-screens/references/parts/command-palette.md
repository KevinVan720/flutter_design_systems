# Command palette: `SketchCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`SketchMenuBar`](menu-bar.md) for showing which commands there are.
- [`SketchSearchField`](search-field.md) for finding an item in a list.

## How it is made

`SketchCommandPalette(…)`

- `required List<SketchCommand> commands`: The commands it searches.
- `ValueChanged<SketchCommand>? onSelected`: A command run (after its own `SketchCommand.onPressed`).
- `String? hintText`: What the empty box says; null: the app's word for search.
- `String? emptyText`: What it says when nothing matches; null: the app's "No results".
- `bool autofocus = false`: Whether the box takes the focus once built.
- `SketchStyle? fieldStyle`: Overrides for the search box, over `SketchThemeData.textFieldStyle`: its paper, overlay, line, outline, shadows, space and size, as a text field reads them; the typed text (`RawStyle.foregroundColor`, `RawStyle.textStyle`) and the glyph (`RawStyle.iconColor`, `RawStyle.iconSize`).

## Its pieces

`SketchCommand(…)`

- `required String label`: Its name.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `String? group`: The heading it is listed under.
- `Widget? icon`: Its glyph.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘N).
- `List<String> keywords = const []`: Other text it is found by.

Used with it: [`SketchButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchButton(
        onPressed: () => showSketchCommandPalette(
          context,
          commands: [
            SketchCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            SketchCommand(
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
