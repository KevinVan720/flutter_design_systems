# Command palette: `CarbonCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`CarbonMenuBar`](menu-bar.md) for showing which commands there are.
- [`CarbonSearchField`](search-field.md) for finding an item in a list.

## How it is made

`CarbonCommandPalette(…)`

- `required List<CarbonCommand> commands`: The commands it searches.
- `ValueChanged<CarbonCommand>? onSelected`: A command run (after its own `CarbonCommand.onPressed`).
- `String? hintText`: What the empty box says; null: the app's word for search.
- `String? emptyText`: What it says when nothing matches; null: the app's "No results".
- `bool autofocus = false`: Whether the box takes the focus once built.
- `CarbonStyle? fieldStyle`: Overrides for the search box, over `CarbonThemeData.textFieldStyle`: its fill, overlay, line, outline, shadows, padding and size, as a text field reads them; the typed text (`RawStyle.foregroundColor`, `RawStyle.textStyle`) and the icon (`RawStyle.iconColor`, `RawStyle.iconSize`).

## Its pieces

`CarbonCommand(…)`

- `required String label`: Its name.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `String? group`: The heading it is listed under.
- `Widget? icon`: Its glyph.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘N).
- `List<String> keywords = const []`: Other words it is found by.

Used with it: [`CarbonButton`](button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonButton(
        onPressed: () => showCarbonCommandPalette(
          context,
          commands: [
            CarbonCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            CarbonCommand(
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
