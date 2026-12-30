# List row: `Fluent2ListItem`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`Fluent2Card`](card.md) for an item with more content and actions of its own.
- [`Fluent2ListSection`](grouped-list.md) for rows that belong under one name.
- [`Fluent2Table`](table.md) for comparing several facts of each item.

## How it is made

`Fluent2ListItem(…)`

- `required Widget title`: The item's main text.
- `Widget? subtitle`: The line under the title.
- `Widget? leading`: Places a widget before the main label.
- `Widget? icon`: An icon at the start where there is no leading part.
- `Widget? value`: A value at the end, before trailing (Monthly, 12 MB).
- `Widget? trailing`: Places a widget at the trailing edge.
- `bool chevron = false`: The chevron of a row that opens a page.
- `Widget? action`: A button at the end that is pressed on its own, such as one for a menu.
- `VoidCallback? onTap`: What a press on the row does.
- `VoidCallback? onLongPress`: What a long press does (the row's menu on a phone).
- `bool selected = false`: Marks the row the page is about (the open thread).
- `bool? checked`: Sets the row’s checked state.
- `ValueChanged<bool>? onChanged`: Asked for the other state when a selection row is pressed.
- `bool enabled = true`: False draws the row disabled and inert.
- `String? semanticLabel`: Names the component for a screen reader.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
    child: Fluent2ListItem(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
