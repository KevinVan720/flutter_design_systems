# List row: `ClayListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`ClayCard`](card.md) for an item with more content and actions of its own.
- [`ClayGroup`](grouped-list.md) for rows that belong under one name.
- [`ClayTable`](table.md) for comparing several facts of each item.

## How it is made

`ClayListTile(…)`

- `required Widget title`: The row's text.
- `Widget? subtitle`: A second line under the title.
- `Widget? leading`: An icon or a badge before them.
- `double leadingSize = 36`: The width of the `leading` slot: 36, a glyph's badge; a file's or a photo's thumbnail takes more (48) to be made out.
- `Widget? trailing`: A control at the row's end (a switch, a checkbox).
- `String? trailingText`: A value at the row's end.
- `VoidCallback? onTap`: Called when the row is pressed; null: the row is not a control.
- `bool selected = false`: Whether the row is the one shown beside the list (a list beside its detail).
- `bool? checked`: Whether the row is itself a checkbox (a trailing `ClayCheckbox` its press ticks), and ticked: a screen reader hears a checkbox and its state, not a button.
- `bool? toggled`: Whether the row is itself a switch (a trailing `ClaySwitch` its press turns), and on: a screen reader hears a switch and its state, not a button.
- `bool? showChevron`: Whether a chevron shows at the end; by default when onTap is set and no trailing control is.
- `bool isDestructiveAction = false`: Whether the row destroys something: its text in the error colour.
- `bool enabled = true`: Whether the row is on.
- `String? semanticLabel`: What a screen reader says for the row, when not its text.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:clay_ui/clay_ui.dart';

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
    child: ClayListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
