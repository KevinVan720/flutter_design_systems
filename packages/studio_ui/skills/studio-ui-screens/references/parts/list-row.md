# List row: `StudioListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`StudioPanel`](card.md) for an item with more content and actions of its own.
- [`StudioListGroup`](grouped-list.md) for rows that belong under one name.
- [`StudioTable`](table.md) for comparing several facts of each item.

## How it is made

`StudioListTile(…)`

- `required Widget title`: The row’s main text.
- `Widget? subtitle`: A second line under the title.
- `Widget? leading`: An icon or a picture at its start.
- `Widget? trailing`: A control at its end.
- `Widget? trailingText`: A value at its end, in the muted colour.
- `VoidCallback? onTap`: What a press does.
- `bool selected = false`: Whether it is the row shown beside the list.
- `bool? showChevron`: Controls the directional indicator at the end of the row.
- `bool isDestructiveAction = false`: Marks the row as a destructive action.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: What a screen reader calls it, when not its title.

`StudioListTile.toggle(…)`: A row that is a switch showing `value`; the whole row turns it. Also takes `required bool value`, `required ValueChanged<bool>? onChanged`. Without `trailing`, `trailingText`, `onTap`, `selected`, `showChevron`, `isDestructiveAction`.

`StudioListTile.check(…)`: A row that is a checkbox showing `value`; the whole row ticks it, its box at the end where a toggle row's switch stands. Also takes `required bool value`, `required ValueChanged<bool>? onChanged`. Without `trailing`, `trailingText`, `onTap`, `selected`, `showChevron`, `isDestructiveAction`.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:studio_ui/studio_ui.dart';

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
    child: StudioListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
