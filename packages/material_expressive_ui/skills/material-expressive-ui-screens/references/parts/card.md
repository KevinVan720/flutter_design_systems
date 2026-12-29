# Card: `ExpressiveCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`ExpressiveListTile`](list-row.md) for many items of the same kind.
- [`ExpressiveListSection`](grouped-list.md) for settings and other rows that belong together.
- [`ExpressiveStat`](stat-tile.md) for a single figure.

## How it is made

`ExpressiveCard(…)`

- `required Widget child`: The card's content.
- `ExpressiveCardVariant variant = ExpressiveCardVariant.filled`: The card's style.
- `VoidCallback? onPressed`: Handles activation when the component is interactive.
- `VoidCallback? onLongPress`: What a long press on the card does.
- `EdgeInsetsGeometry? padding`: Sets the space between the frame and its content.
- `String? semanticLabel`: What a screen reader says for the card, over its content's own text.
- `bool dragged = false`: Applies the visual treatment for a dragged item.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.

`ExpressiveCard.elevated(…)`: Compose's `ElevatedCard`. Without `variant`.

`ExpressiveCard.filled(…)`: Compose's `Card`. Without `variant`.

`ExpressiveCard.outlined(…)`: Compose's `OutlinedCard`. Without `variant`.

## Its pieces

`ExpressiveCardVariant`: `elevated`, `filled`, `outlined`

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      child: ExpressiveCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Route note'),
              const SizedBox(height: 12),
              const Text('Meet at the west entrance.'),
              const SizedBox(height: 12),
              ExpressiveOutlinedButton(
                child: Text(pinned ? 'Unpin' : 'Pin'),
                onPressed: () => setState(() => pinned = !pinned),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
```
