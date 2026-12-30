# Card: `CyberdeckCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`CyberdeckListTile`](list-row.md) for many items of the same kind.
- [`CyberdeckDataFrame`](grouped-list.md) for settings and other rows that belong together.
- [`CyberdeckStat`](stat-tile.md) for a single figure.

## How it is made

`CyberdeckCard(…)`

- `required Widget child`: What is on the card.
- `bool hero = false`: Whether it is the most important card of a page, with stripes and a stronger line.
- `VoidCallback? onTap`: Called when the card is pressed; null for a card that can't be.
- `String? semanticLabel`: The name for a screen reader, if the card can be pressed.
- `WidgetStatesController? statesController`: Its states, to read or to set.

Used with it: [`CyberdeckButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      child: CyberdeckCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            CyberdeckButton(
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
