# List row: `SpectrumListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`SpectrumCard`](card.md) for an item with more content and actions of its own.
- [`SpectrumList`](grouped-list.md) for rows that belong under one name.
- [`SpectrumTable`](table.md) for comparing several facts of each item.

## How it is made

`SpectrumListTile(…)`

- `required Widget title`: The first line of the row.
- `Widget? description`: A second line in a softer grey.
- `Widget? leading`: An icon or avatar before the text.
- `Widget? trailing`: A value, icon or control at the end of the row.
- `VoidCallback? onPressed`: Called when the row is tapped. Without it the row is not a button.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool isSelected = false`: Whether this is the chosen row.
- `ValueChanged<bool>? onSelectedChanged`: Called with the new value of the checkbox; null shows no checkbox.
- `bool enabled = true`: Whether the row can be used.
- `String? semanticLabel`: The name for a screen reader; the texts when null.
- `FocusNode? focusNode`: The focus node of a row that can be pressed; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
    child: SpectrumListTile(
      title: const Text('Route change'),
      description: Text(read ? 'Read' : 'Unread'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}
```
