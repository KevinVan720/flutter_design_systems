# Card: `ClayCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`ClayListTile`](list-row.md) for many items of the same kind.
- [`ClayGroup`](grouped-list.md) for settings and other rows that belong together.
- [`ClayStat`](stat-tile.md) for a single figure.

## How it is made

`ClayCard(…)`

- `required Widget child`: The content.
- `VoidCallback? onTap`: Called when it is pressed; null for a card that isn't a button.
- `EdgeInsetsGeometry padding = const EdgeInsets.all(ClaySpacing.roomy)`: The space between the card's edge and `child`.
- `Color? color`: The colour of the card, such as a pastel colour; null uses that of the theme.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`ClayButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      child: ClayCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            ClayButton(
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
