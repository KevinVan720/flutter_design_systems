# Card: `CarbonCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`CarbonListTile`](list-row.md) for many items of the same kind.
- [`CarbonListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`CarbonStat`](stat-tile.md) for a single figure.

## How it is made

`CarbonCard(…)`

- `required Widget child`: What is inside.
- `EdgeInsetsGeometry? padding`: The space inside; null uses the style's `padding`, or 16.
- `VoidCallback? onTap`: Called when pressed; null for a card that isn't a button.
- `bool featured = false`: Whether it stands out, with a line in the accent colour along its top.
- `String? semanticLabel`: The name for a screen reader, when it has `onTap`.

Used with it: [`CarbonButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      child: CarbonCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            CarbonButton(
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
