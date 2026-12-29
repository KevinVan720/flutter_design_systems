# Card: `LacquerCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`LacquerListTile`](list-row.md) for many items of the same kind.
- [`LacquerListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`LacquerStat`](stat-tile.md) for a single figure.

## How it is made

`LacquerCard(…)`

- `required Widget child`: What it holds.
- `LacquerCardOrnament ornament = LacquerCardOrnament.full`: How much ornament it wears.
- `bool hero = false`: Whether it is the screen's showpiece.
- `EdgeInsetsGeometry? padding`: The padding round `child` inside the frame; 24 (28 on a hero) when null.
- `VoidCallback? onTap`: What a press does; null, not a button.
- `String? semanticLabel`: Its name to a screen reader, as a button.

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
