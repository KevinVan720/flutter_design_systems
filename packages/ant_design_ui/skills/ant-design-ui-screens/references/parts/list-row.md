# List row: `AntListItem`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`AntCard`](card.md) for an item with more content and actions of its own.
- [`AntList`](grouped-list.md) for rows that belong under one name.
- [`AntTable`](table.md) for comparing several facts of each item.

## How it is made

`AntListItem(…)`

- `required Widget title`: Its first line.
- `Widget? description`: Its second line, quiet.
- `Widget? leading`: What stands before the words: an icon, a picture, a check box.
- `Widget? extra`: What stands at its end: quiet words, a switch, buttons.
- `bool? arrow`: Whether an arrow at its end says that it leads on; on a phone, a row that can be pressed has one when null.
- `VoidCallback? onPressed`: Called on a press; null for a row that is not pressed.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool isSelected = false`: Whether it is the one that shows beside the list.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader; the texts when null.
- `FocusNode? focusNode`: The focus node of a row that can be pressed; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    child: AntListItem(
      title: const Text('Route change'),
      description: Text(read ? 'Read' : 'Unread'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}
```
