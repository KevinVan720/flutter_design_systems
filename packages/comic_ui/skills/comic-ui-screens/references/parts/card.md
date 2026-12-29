# Card: `ComicCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`ComicListTile`](list-row.md) for many items of the same kind.
- [`ComicListSection`](grouped-list.md) for settings and other rows that belong together.
- [`ComicStat`](stat-tile.md) for a single figure.

## How it is made

`ComicCard(…)`

- `required Widget title`: The card's heading.
- `required List<Widget> children`: Content in reading order.

Used with it: [`ComicButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      child: ComicCard(
        title: Text('Route note'),
        children: [
          const Text('Meet at the west entrance.'),
          ComicButton(
            child: Text(pinned ? 'Unpin' : 'Pin'),
            onPressed: () => setState(() => pinned = !pinned),
          ),
        ],
      ),
    ),
  );
}
```
