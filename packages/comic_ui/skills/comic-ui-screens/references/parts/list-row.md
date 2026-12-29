# List row: `ComicListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`ComicCard`](card.md) for an item with more content and actions of its own.
- [`ComicListSection`](grouped-list.md) for rows that belong under one name.
- [`ComicTable`](table.md) for comparing several facts of each item.

## How it is made

`ComicListTile(…)`

- `required Widget title`: The primary heading.
- `Widget? subtitle`: Adds a second line below the title.
- `Widget? note`: Adds a short secondary note.
- `Widget? leading`: Places a widget before the main label.
- `Widget? trailing`: A figure or a ComicTag beside the title, or below when it needs more room.
- `Widget? action`: Places a secondary action beside the row’s contents.
- `VoidCallback? onTap`: The whole row opens something.
- `bool? isFirst`: Applies the treatment for the first row in a group.
- `String? semanticLabel`: Overrides the spoken row name.
- `bool selected = false`: Marks the row as selected.
- `bool isDestructiveAction = false`: Selection and destructive emphasis.
- `bool enabled = true`: Controls whether the row accepts input.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:comic_ui/comic_ui.dart';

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
    child: ComicListTile(
      title: Text('Route change'),
      semanticLabel: read ? 'Route change, read' : 'Route change, unread',
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
