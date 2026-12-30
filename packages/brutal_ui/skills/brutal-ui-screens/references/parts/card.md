# Card: `BrutalBlock`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`BrutalListTile`](list-row.md) for many items of the same kind.
- [`BrutalListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`BrutalStat`](stat-tile.md) for a single figure.

## How it is made

`BrutalBlock(…)`

- `required Widget child`: The content.
- `VoidCallback? onTap`: Called on a tap; null for a card that can't be tapped.
- `bool lead = false`: Whether it has the hard shadow although it can't be tapped, as the most important card of a page.
- `Color? color`: The colour of the card; null uses that of the style, or `BrutalColors.surface`.
- `EdgeInsetsGeometry? padding`: The space round `child`; null uses that of the style, or 16.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`BrutalButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      child: BrutalBlock(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            BrutalButton(
              child: Text(pinned ? 'Unpin' : 'Pin'),
              onPressed: () => setState(() => pinned = !pinned),
            ),
          ],
        ),
      ),
    ),
  );
}
```
