# Card: `PixelCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`PixelListTile`](list-row.md) for many items of the same kind.
- [`PixelListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`PixelStat`](stat-tile.md) for a single figure.

## How it is made

`PixelCard(…)`

- `required Widget child`: What the card holds.
- `VoidCallback? onTap`: Called when the card is pressed; a pressable card sinks onto its drop.
- `bool selected = false`: Whether it is the chosen one: its frame doubles in the fill colour.
- `int padding = 6`: The room inside, in art pixels.
- `String? semanticLabel`: What a screen reader says for a pressable card.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      child: PixelCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const PixelGapY(6),
            const Text('Meet at the west entrance.'),
            const PixelGapY(6),
            PixelButton(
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
