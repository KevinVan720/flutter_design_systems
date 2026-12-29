# Card: `TermPane`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`TermListTile`](list-row.md) for many items of the same kind.
- [`TermStat`](stat-tile.md) for a single figure.

## How it is made

`TermPane(…)`

- `Widget? title`: The main heading or row label.
- `Widget? trailing`: The text cuts into the top line at the end, dim: a count, a branch, a state.
- `Color? trailingColor`: The colour of `trailing` where it is a state to see at a glance (a run `failed` in the danger colour); null: dim.
- `Widget? footer`: The text cuts into the bottom line at the start, dim: the keys that work here, a note.
- `bool? focused`: Whether the line is doubled; null: while focus is inside the pane.
- `bool raised = false`: Whether the pane floats over the screen (a dialog, a menu, a toast): filled with the theme's surface.
- `EdgeInsetsGeometry? padding`: Sets the space inside the component.
- `required Widget child`: Supplies the contents of the component.

`TermPane.list(…)`: A frame round `children`, rows that run from line to line inside it: a list's rows, each holding its own one-cell inset. Also takes `required List<Widget> children`. Without `padding`, `child`.

Used with it: [`TermButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});
  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: TermPane(
        title: Text('Route note'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            TermButton(
              label: Text(pinned ? 'Unpin' : 'Pin'),
              onPressed: () => setState(() => pinned = !pinned),
            ),
          ],
        ),
      ),
    ),
  );
}
```
