# List row: `PolariscopeListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`PolariscopeCard`](card.md) for an item with more content and actions of its own.
- [`PolariscopeListGroup`](grouped-list.md) for rows that belong under one name.
- [`PolariscopeTable`](table.md) for comparing several facts of each item.

## How it is made

`PolariscopeListTile(…)`

- `required Widget title`: The row's first line.
- `Widget? subtitle`: A second line, softer.
- `Widget? leading`: A glyph or avatar before the words.
- `Widget? trailing`: A value, glyph or control at the end.
- `VoidCallback? onTap`: Makes the row a target; null: a plain row.
- `bool selected = false`: Whether the row is the chosen one.
- `bool enabled = true`: Whether the row takes a touch.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
    child: PolariscopeListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
