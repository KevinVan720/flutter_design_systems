# Card: `AuroraCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`AuroraListTile`](list-row.md) for many items of the same kind.
- [`AuroraListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`AuroraStat`](stat-tile.md) for a single figure.

## How it is made

`AuroraCard(…)`

- `required Widget child`: The content of the card.
- `VoidCallback? onTap`: Called when the card is tapped. Without it the card is not a button.
- `bool running = false`: Whether the card shows something in progress, such as a running timer.
- `String? semanticLabel`: What a screen reader says in place of what is on it.
- `FocusNode? focusNode`: Its focus when it is pressed; its own when null.
- `WidgetStatesController? statesController`: Its states when it is pressed, to read or to set.

Used with it: [`AuroraButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      child: AuroraCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 8),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            AuroraButton(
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
