# Card: `BrutalBlock`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`BrutalListTile`](list-row.md) for many items of the same kind.
- [`BrutalListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`BrutalStat`](stat-tile.md) for a single figure.

## How it is made

`BrutalBlock(…)`

- `required Widget child`: What it holds.
- `VoidCallback? onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `bool lead = false`: Whether it is the screen's lead block, raised on the hard shadow.
- `Color? color`: Overrides the component’s colour.
- `EdgeInsetsGeometry? padding`: Sets the space between the frame and its content.
- `String? semanticLabel`: What a screen reader calls it when it is a button.

Used with it: [`BrutalButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      child: BrutalBlock(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            BrutalButton(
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
