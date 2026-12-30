# List row: `PixelListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`PixelCard`](card.md) for an item with more content and actions of its own.
- [`PixelListGroup`](grouped-list.md) for rows that belong under one name.
- [`PixelTable`](table.md) for comparing several facts of each item.

## How it is made

`PixelListTile(…)`

- `required Widget title`: The row's text.
- `Widget? subtitle`: A supporting line.
- `Widget? leading`: A glyph at its start.
- `Widget? trailing`: A control or a value at its end (a switch, a count, a time).
- `VoidCallback? onTap`: Called when the row is pressed; null for a row that is only read.
- `bool selected = false`: Whether the row is the chosen one (the note open beside the list).
- `bool enabled = true`: Whether the row is on.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    child: PixelListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
