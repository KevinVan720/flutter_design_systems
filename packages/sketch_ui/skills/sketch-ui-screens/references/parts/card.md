# Card: `SketchCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`SketchListTile`](list-row.md) for many items of the same kind.
- [`SketchListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`SketchStat`](stat-tile.md) for a single figure.

## How it is made

`SketchCard(…)`

- `required Widget child`: The content.
- `EdgeInsetsGeometry? padding`: The space between the card's edge and `child`; null uses the style's, or else 16.
- `VoidCallback? onTap`: Called when it is pressed; null for a card that isn't a button.
- `bool featured = false`: Whether it stands out, with a stronger outline.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`SketchButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      child: SketchCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            SketchButton(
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
