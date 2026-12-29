# List row: `GlossListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`GlossCard`](card.md) for an item with more content and actions of its own.
- [`GlossWell`](grouped-list.md) for rows that belong under one name.
- [`GlossTable`](table.md) for comparing several facts of each item.

## How it is made

`GlossListTile(…)`

- `required Widget title`: The row's name.
- `Widget? subtitle`: A second line.
- `Widget? leading`: An icon at the row's start.
- `Widget? trailing`: A control at the row's end (a switch, a stepper).
- `Widget? value`: Shows the row’s value at its trailing edge.
- `VoidCallback? onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `bool selected = false`: Indicates whether the item is selected.
- `bool? showChevron`: Controls the directional indicator at the end of the row.
- `bool isDestructiveAction = false`: Applies the destructive treatment to the row.
- `bool enabled = true`: Whether the row takes presses.
- `String? semanticLabel`: What a screen reader says, when not the row's text.
- `double leadingSize = 24`: The square `leading` stands in: a glyph's, 24, by default; larger for a picture to make out (a file's thumbnail, 40 or more).

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ReadMessage extends StatefulWidget {
  const ReadMessage({super.key});
  @override
  State<ReadMessage> createState() => _ReadMessageState();
}

class _ReadMessageState extends State<ReadMessage> {
  bool read = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: GlossListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
