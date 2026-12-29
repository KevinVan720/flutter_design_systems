# Card: `KeycapCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`KeycapListTile`](list-row.md) for many items of the same kind.
- [`KeycapListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`KeycapStat`](stat-tile.md) for a single figure.

## How it is made

`KeycapCard(…)`

- `required Widget child`: What the card holds.
- `EdgeInsetsGeometry? padding`: The padding round it; defaultPadding when null.
- `VoidCallback? onTap`: Called when the card is pressed.
- `String? semanticLabel`: What a screen reader says for a pressable card.

Used with it: [`KeycapButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      child: KeycapCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            KeycapButton(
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
