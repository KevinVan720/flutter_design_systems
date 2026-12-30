# Card: `HologramCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`HologramListRow`](list-row.md) for many items of the same kind.
- [`HologramListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`HologramStat`](stat-tile.md) for a single figure.

## How it is made

`HologramCard(…)`

- `required Widget child`: The content.
- `VoidCallback? onPressed`: Called on a tap; null for a card that can't be tapped.
- `EdgeInsetsGeometry? padding`: The space round `child`; null uses 16.
- `HologramTone? tone`: The status whose colour the card has.
- `String? semanticLabel`: The name for a screen reader, for a card that can be tapped.

## Its pieces

`HologramTone`: `info`, `success`, `warning`, `danger`

Used with it: [`HologramButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});

  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;

  @override
  Widget build(BuildContext context) {
    final type = HologramTheme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SingleChildScrollView(
        child: HologramCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Route note', style: type.title),
              const SizedBox(height: 8),
              const Text('Meet at the west entrance.'),
              const SizedBox(height: 16),
              HologramButton(
                onPressed: () => setState(() => pinned = !pinned),
                child: Text(pinned ? 'Unpin' : 'Pin'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```
