# Card: `NeumorphicCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`NeumorphicListTile`](list-row.md) for many items of the same kind.
- [`NeumorphicListSection`](grouped-list.md) for settings and other rows that belong together.
- [`NeumorphicStatTile`](stat-tile.md) for a single figure.

## How it is made

`NeumorphicCard(…)`

- `Widget? title`: The primary heading.
- `Widget? subtitle`: Secondary information displayed beside the heading.
- `Widget? trailing`: Optional content at the end of the card heading.
- `double gap = 18`: Space between adjacent children, in logical pixels.
- `List<Widget> children = const []`: The content widgets, in reading order.
- `NeumorphicMerge? merge`: Whether the card, standing in another surface, is moulded from it as the look draws it (`NeumorphicMerge.merge`: a card on a card is a part, with no second big shadow) or moulded on its own (`NeumorphicMerge.separate`: a second slab); null leaves it to the nearest `NeumorphicMergeScope` and the theme's `NeumorphicThemeData.merges`.

## Its pieces

`NeumorphicMerge`: `merge`, `separate`

Used with it: [`NeumorphicButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      child: NeumorphicCard(
        title: Text('Route note'),
        children: [
          const Text('Meet at the west entrance.'),
          NeumorphicButton(
            child: Text(pinned ? 'Unpin' : 'Pin'),
            onPressed: () => setState(() => pinned = !pinned),
          ),
        ],
      ),
    ),
  );
}
```
