# List row: `WeListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`WeCard`](card.md) for an item with more content and actions of its own.
- [`WeListGroup`](grouped-list.md) for rows that belong under one name.
- [`WeTable`](table.md) for comparing several facts of each item.

## How it is made

`WeListTile(…)`

- `required Widget title`: Its first line.
- `Widget? subtitle`: Its second line.
- `Widget? leading`: What stands before the words.
- `Widget? trailing`: What stands after them.
- `VoidCallback? onTap`: Called on a press; null for a row that is not pressed.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool showChevron = false`: Whether an arrow at its end says that it leads on.
- `bool selected = false`: Whether it is the one chosen.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: What a screen reader says in place of its words.
- `FocusNode? focusNode`: Its focus when it is pressed; its own when null.
- `WidgetStatesController? statesController`: Its states when it is pressed, to read or to set.

`WeListTile.toggle(…)`: A row with a switch at `value`. Also takes `required bool value`, `required ValueChanged<bool>? onChanged`. Without `trailing`, `onLongPress`, `showChevron`, `selected`, `enabled`.

Used with it: [`WeListGroup`](grouped-list.md).

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: WeListGroup(
      children: [
        WeListTile(
          title: const Text('Route change'),
          subtitle: Text(read ? 'Read' : 'Unread'),
          onTap: () => setState(() => read = !read),
        ),
      ],
    ),
  );
}
```
