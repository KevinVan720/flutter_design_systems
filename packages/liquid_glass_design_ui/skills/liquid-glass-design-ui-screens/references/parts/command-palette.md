# Command palette: `showGlassCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`GlassMenuBar`](menu-bar.md) for showing which commands there are.
- [`GlassSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showGlassCommandPalette(context, …)` gives `Future<void>`: Lays a `GlassCommandPalette` of `commands` over the page, dimmed, under the top bar's row, with the keyboard in its field.

- `BuildContext context`
- `required List<GlassCommand> commands`: The commands, in the order they are shown when nothing is typed.
- `String? hintText`: Shown in the field while it is empty.
- `String? emptyText`: Shown when nothing answers what is typed.
- `String? semanticLabel`: What a screen reader calls the palette.
- `Brightness? brightness`

## Its pieces

`GlassCommand(…)`

- `required String label`: What it says, and what a screen reader says.
- `Widget? icon`: Comes before the `label`.
- `SingleActivator? shortcut`: The keys that do it too, shown at the end of its row as a Mac shows them (⇧⌘N), and told to a screen reader.
- `List<String> keywords = const []`: Other words it is found by.
- `String? section`: The heading it stands under, together with all that have the same one ("Go to").
- `required VoidCallback? onPressed`: Called when it is chosen.
- `bool isDestructiveAction = false`: Whether it destroys something: it is red.

Used with it: [`GlassButton`](icon-button.md).

## Find a note command

Open Commands and search for Review. Run Review note to change the note’s status. The Reset note command restores the draft.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      GlassButton(
        onPressed: () => showGlassCommandPalette(
          context,
          commands: [
            GlassCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            GlassCommand(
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
