# Card: `GlossCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`GlossListTile`](list-row.md) for many items of the same kind.
- [`GlossWell`](grouped-list.md) for settings and other rows that belong together.
- [`GlossStat`](stat-tile.md) for a single figure.

## How it is made

`GlossCard(…)`

- `required Widget child`: What it holds.
- `VoidCallback? onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `EdgeInsetsGeometry padding = const EdgeInsets.all(GlossSpacing.regular)`: The padding inside its rim.
- `String? semanticLabel`: What a screen reader says for a pressable card.

Used with it: [`GlossButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      child: GlossCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            GlossButton(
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
