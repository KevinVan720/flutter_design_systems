# List row: `LacquerListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`LacquerCard`](card.md) for an item with more content and actions of its own.
- [`LacquerListGroup`](grouped-list.md) for rows that belong under one name.
- [`LacquerTable`](table.md) for comparing several facts of each item.

## How it is made

`LacquerListTile(…)`

- `required Widget title`: Its text.
- `Widget? subtitle`: A line under the title.
- `Widget? leading`: A part at its start (a cover, an icon).
- `Widget? trailing`: A part at its end (a menu button, a chevron).
- `Widget? value`: A value at its end, as its own text ("Fiction").
- `Widget? below`: A part under the text (a tag).
- `VoidCallback? onTap`: What a press does; null, the row is not a button.
- `bool selected = false`: Whether it is the chosen row (a list beside its detail).
- `String? semanticLabel`: Its name to a screen reader, when not its text.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
    child: LacquerListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
