# List row: `MinimalListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`MinimalCard`](card.md) for an item with more content and actions of its own.
- [`MinimalListSection`](grouped-list.md) for rows that belong under one name.
- [`MinimalTable`](table.md) for comparing several facts of each item.

## How it is made

`MinimalListTile(…)`

- `required Widget title`: What the row is.
- `Widget? subtitle`: One caption line under the title.
- `Widget? below`: Places secondary content beneath the row’s title and subtitle.
- `Widget? icon`: The row's 18 px icon, in the quiet colour unless iconColor says otherwise.
- `Color? iconColor`: Overrides the leading icon’s colour.
- `Widget? leading`: Places a widget before the main label.
- `double? leadingWidth`: Reserves space for the leading content.
- `Widget? trailing`: Places a widget at the trailing edge.
- `Widget? meta`: Displays a short secondary value beside the title.
- `double? metaWidth`: Reserves room for the secondary value.
- `String? metaLabel`: Supplies the accessible name for the secondary value.
- `VoidCallback? onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `bool chevron = false`: Show a chevron affordance (the row pushes a page).
- `bool destructive = false`: Applies the destructive treatment to the row.
- `bool? selected`: Indicates whether the item is selected.
- `bool muted = false`: Uses the muted text treatment for this row.
- `bool dense = false`: Uses tighter row spacing.
- `bool enabled = true`: Controls whether the row accepts input.
- `EdgeInsetsGeometry? padding`: Sets the space between the frame and its content.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
    child: MinimalListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
