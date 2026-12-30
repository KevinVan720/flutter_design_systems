# Card: `TermPane`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`TermListTile`](list-row.md) for many items of the same kind.
- [`TermStat`](stat-tile.md) for a single figure.

## How it is made

`TermPane(…)`

- `Widget? title`: The title, in the top of the frame.
- `Widget? trailing`: A second text at the end of the top, such as a number.
- `Color? trailingColor`: The colour of `trailing`; null takes that of secondary text.
- `Widget? footer`: A text in the bottom of the frame.
- `bool? focused`: Whether the line is double; null makes it so while something inside has the focus.
- `bool raised = false`: Whether it has the background of something over the page, such as a menu.
- `EdgeInsetsGeometry? padding`: The space inside the frame; null takes that of the style, or else one cell at each side.
- `required Widget child`: What is inside.

`TermPane.list(…)`: A frame around rows, such as `TermListTile`s, without padding. Also takes `required List<Widget> children`. Without `padding`, `child`.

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
