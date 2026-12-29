# List row: `BacklitListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`BacklitCard`](card.md) for an item with more content and actions of its own.
- [`BacklitListGroup`](grouped-list.md) for rows that belong under one name.
- [`BacklitTable`](table.md) for comparing several facts of each item.

## How it is made

`BacklitListTile(…)`

- `required Widget title`: The row's first line.
- `Widget? subtitle`: A second line, softer.
- `Widget? leading`: An icon or avatar before the words.
- `Widget? trailing`: A value, icon or control at the end.
- `VoidCallback? onTap`: Makes the row a target; null: a plain row.
- `VoidCallback? onLongPress`: Called when the row is held.
- `bool selected = false`: Whether the row is the chosen one.
- `bool enabled = true`: Whether the row takes a touch.
- `String? semanticLabel`: What a screen reader says in place of the words.
- `FocusNode? focusNode`: Its focus when it is pressed; its own when null.
- `WidgetStatesController? statesController`: Its states when it is pressed, to read or to set.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
    child: BacklitListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
