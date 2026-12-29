# Card: `MinimalCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`MinimalListTile`](list-row.md) for many items of the same kind.
- [`MinimalListSection`](grouped-list.md) for settings and other rows that belong together.
- [`MinimalStat`](stat-tile.md) for a single figure.

## How it is made

`MinimalCard(…)`

- `required Widget child`: Its content.
- `EdgeInsetsGeometry? padding`: Sets the space between the frame and its content.
- `VoidCallback? onPressed`: Makes the whole card one control. Null is a static card.
- `MinimalCardTreatment? treatment`: Selects the card’s surface treatment, such as flat, raised or tinted.
- `bool? selected`: Indicates whether the item is selected.
- `String? semanticLabel`: What a screen reader announces for a tappable card whose content has no text.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

## Its pieces

`MinimalCardTreatment`: `outlined`, `flat`, `raised`, `tinted`, `inset`

Used with it: [`MinimalButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      child: MinimalCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            MinimalButton(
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
