# List row: `NothingListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`NothingCard`](card.md) for an item with more content and actions of its own.
- [`NothingListGroup`](grouped-list.md) for rows that belong under one name.
- [`NothingTable`](table.md) for comparing several facts of each item.

## How it is made

`NothingListTile(…)`

- `required Widget title`: The first line of the row.
- `Widget? subtitle`: A second line in a softer grey.
- `Widget? leading`: An icon or avatar before the text.
- `Widget? trailing`: A value, icon or control at the end of the row.
- `VoidCallback? onTap`: Called when the row is tapped. Without it the row is not a button.
- `VoidCallback? onLongPress`: Called when the row is held down.
- `bool selected = false`: Whether this is the chosen row.
- `bool enabled = true`: Whether the row can be used.
- `String? semanticLabel`: What a screen reader says in place of its words.
- `FocusNode? focusNode`: Its focus when it is pressed; its own when null.
- `WidgetStatesController? statesController`: Its states when it is pressed, to read or to set.

`NothingListTile.toggle(…)`: A row with a switch at `value`. Also takes `required bool value`, `required ValueChanged<bool>? onChanged`, `bool isMain = false`. Without `trailing`, `onLongPress`, `selected`, `enabled`.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
    child: NothingListTile(
      title: const Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
