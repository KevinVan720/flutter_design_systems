# Card: `BacklitCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`BacklitListTile`](list-row.md) for many items of the same kind.
- [`BacklitListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`BacklitStat`](stat-tile.md) for a single figure.

## How it is made

`BacklitCard(…)`

- `required Widget child`: The card's content.
- `VoidCallback? onTap`: Called when the card is pressed; null: it is no button.
- `bool running = false`: Whether it stands for something that goes on: the card glows.
- `String? semanticLabel`: What a screen reader calls a card that can be pressed.
- `FocusNode? focusNode`: Its focus when it is pressed; its own when null.
- `WidgetStatesController? statesController`: Its states when it is pressed, to read or to set.

Used with it: [`BacklitButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      child: BacklitCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 8),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            BacklitButton(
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
