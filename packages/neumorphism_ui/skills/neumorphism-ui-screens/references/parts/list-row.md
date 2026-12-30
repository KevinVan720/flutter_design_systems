# List row: `NeumorphicListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`NeumorphicCard`](card.md) for an item with more content and actions of its own.
- [`NeumorphicListSection`](grouped-list.md) for rows that belong under one name.
- [`NeumorphicTable`](table.md) for comparing several facts of each item.

## How it is made

`NeumorphicListTile(…)`

- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `required Widget title`: The primary heading.
- `Widget? subtitle`: Secondary information displayed beside the heading.
- `Widget? note`: Supporting text displayed with the primary content.
- `String? semanticLabel`: The name for a screen reader; null reads the texts of the row.
- `Widget? leading`: Places a widget before the main label.
- `Widget? trailing`: A figure or a NeumorphicStatus beside the title, held to a share of the row.
- `Widget? action`: Places a secondary action beside the row’s contents.
- `VoidCallback? onPressed`: The whole row opens something.
- `bool selected = false`: Indicates whether the item is selected.
- `bool isFirst = false`: Applies the treatment for the first row in a group.
- `bool dense = false`: Uses tighter row spacing.
- `bool top = false`: The mark shows at the row's top, for a meta that may wrap.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
    child: NeumorphicListTile(
      title: Text(read ? 'Route change, read' : 'Route change, unread'),
      subtitle: Text('Service notice'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}
```
