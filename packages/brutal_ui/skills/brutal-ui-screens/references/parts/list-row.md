# List row: `BrutalListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`BrutalBlock`](card.md) for an item with more content and actions of its own.
- [`BrutalListGroup`](grouped-list.md) for rows that belong under one name.
- [`BrutalTable`](table.md) for comparing several facts of each item.

## How it is made

`BrutalListTile(…)`

- `required Widget title`: The row's text.
- `Widget? subtitle`: A second line under title.
- `Widget? leading`: An icon at the start, 24 px.
- `double leadingSize = 24`: The side of the square `leading` is seated in: 24 for a glyph or a monogram, more for a thumbnail a person makes out (40 or more), its words moving along with it.
- `Widget? trailing`: Places a widget at the trailing edge.
- `String? trailingText`: A value at the end, in the muted colour.
- `VoidCallback? onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `bool selected = false`: Whether the row is selected, filled with the foreground colour.
- `bool? showChevron`: Controls the directional indicator at the end of the row.
- `bool isDestructiveAction = false`: Applies the destructive treatment to the row.
- `bool enabled = true`: Controls whether the row accepts input.
- `String? semanticLabel`: What a screen reader calls it when title is not the right name.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
    child: BrutalListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
