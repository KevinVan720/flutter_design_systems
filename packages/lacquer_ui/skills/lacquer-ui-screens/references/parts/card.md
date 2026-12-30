# Card: `LacquerCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`LacquerListTile`](list-row.md) for many items of the same kind.
- [`LacquerListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`LacquerStat`](stat-tile.md) for a single figure.

## How it is made

`LacquerCard(…)`

- `required Widget child`: The content.
- `LacquerCardOrnament ornament = LacquerCardOrnament.full`: How much of the theme's frame it has.
- `bool hero = false`: Whether it is the main card of a page.
- `EdgeInsetsGeometry? padding`: The space inside its border; when null, that of the style, or else 24, or 28 for a `hero`.
- `VoidCallback? onTap`: Called when pressed; null for a card that can't be pressed.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`LacquerCardOrnament`: `quiet`, `full`, `single`

Used with it: [`LacquerButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      child: LacquerCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            LacquerButton(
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
