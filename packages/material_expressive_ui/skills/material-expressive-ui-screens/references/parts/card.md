# Card: `ExpressiveCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`ExpressiveListTile`](list-row.md) for many items of the same kind.
- [`ExpressiveListSection`](grouped-list.md) for settings and other rows that belong together.
- [`ExpressiveStat`](stat-tile.md) for a single figure.

## How it is made

`ExpressiveCard(…)`

- `required Widget child`: The content.
- `ExpressiveCardVariant variant = ExpressiveCardVariant.filled`: The kind.
- `VoidCallback? onPressed`: Called when pressed; null for a card that can't be pressed.
- `VoidCallback? onLongPress`: Called on a long press.
- `EdgeInsetsGeometry? padding`: The space around `child`.
- `String? semanticLabel`: The name for a screen reader, in place of the text in the card.
- `bool dragged = false`: Whether it is being dragged.
- `FocusNode? focusNode`: The focus node of a card that can be pressed; null creates one.

`ExpressiveCard.elevated(…)`: A card with a shadow. Without `variant`.

`ExpressiveCard.filled(…)`: A card with a background. Without `variant`.

`ExpressiveCard.outlined(…)`: A card with a border. Without `variant`.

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
