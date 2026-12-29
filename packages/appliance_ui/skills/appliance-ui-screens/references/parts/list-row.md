# List row: `ApplianceListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`AppliancePanel`](card.md) for an item with more content and actions of its own.
- [`ApplianceListGroup`](grouped-list.md) for rows that belong under one name.
- [`ApplianceTable`](table.md) for comparing several facts of each item.

## How it is made

`ApplianceListTile(…)`

- `required Widget title`: The row's text.
- `Widget? subtitle`: A supporting line under the title.
- `Widget? leading`: An icon at the start, 20 px.
- `Widget? trailing`: A control at the end (a switch, a checkbox).
- `VoidCallback? onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `bool selected = false`: Whether the row is latched down as the current choice.
- `bool? showChevron`: Controls the directional indicator at the end of the row.
- `bool isDestructiveAction = false`: Applies the destructive treatment to the row.
- `bool enabled = true`: Whether it can be pressed.
- `String? semanticLabel`: The row's name for a screen reader, in place of its text.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    child: ApplianceListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
