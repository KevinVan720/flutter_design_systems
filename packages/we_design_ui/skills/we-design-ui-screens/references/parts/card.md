# Card: `WeCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`WeListTile`](list-row.md) for many items of the same kind.
- [`WeListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`WeStat`](stat-tile.md) for a single figure.

## How it is made

`WeCard(…)`

- `required Widget child`: What stands on it.
- `VoidCallback? onTap`: Called on a press on the card; null for one that is not pressed.
- `bool? inset`: Whether it is a block with round corners rather than white from edge to edge; when null, by the window's width.
- `String? semanticLabel`: What a screen reader says in place of what is on it.
- `FocusNode? focusNode`: Its focus when it is pressed; its own when null.
- `WidgetStatesController? statesController`: Its states when it is pressed, to read or to set.

Used with it: [`WeButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      child: WeCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Route note'),
            const SizedBox(height: 8),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            WeButton(
              onPressed: () => setState(() => pinned = !pinned),
              child: Text(pinned ? 'Unpin' : 'Pin'),
            ),
          ],
        ),
      ),
    ),
  );
}
```
