# List row: `CyberdeckListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`CyberdeckCard`](card.md) for an item with more content and actions of its own.
- [`CyberdeckDataFrame`](grouped-list.md) for rows that belong under one name.
- [`CyberdeckTable`](table.md) for comparing several facts of each item.

## How it is made

`CyberdeckListTile(…)`

- `required Widget title`: The row's first line.
- `Widget? subtitle`: Its second line.
- `Widget? index`: Optional short index (`01`, `02`) set in a ruled tabular monospace column.
- `Widget? leading`: An icon or a thumbnail at its start.
- `Widget? trailing`: A mark, a tag or a figure at its end.
- `VoidCallback? onTap`: Called when the row is pressed; null for a row that is not a button.
- `bool selected = false`: Whether the row is the chosen one: inverted into the fill colour.
- `bool showRule = true`: Whether a 1 px rule runs under it.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `Widget? action`: A button at the end of the row, such as one for a menu, which is pressed apart from it.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
    child: CyberdeckListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
