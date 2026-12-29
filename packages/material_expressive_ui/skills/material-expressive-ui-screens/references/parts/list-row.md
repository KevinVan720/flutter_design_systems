# List row: `ExpressiveListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`ExpressiveCard`](card.md) for an item with more content and actions of its own.
- [`ExpressiveListSection`](grouped-list.md) for rows that belong under one name.
- [`ExpressiveTable`](table.md) for comparing several facts of each item.

## How it is made

`ExpressiveListTile(…)`

- `required Widget title`: Supplies the main title.
- `Widget? overline`: A line above the headline.
- `Widget? subtitle`: Adds a second line below the title.
- `Widget? leading`: Places a widget before the main label.
- `Widget? trailing`: Places a widget at the trailing edge.
- `VoidCallback? onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `VoidCallback? onLongPress`: What a long press does.
- `bool enabled = true`: Controls whether the row accepts input.
- `bool dragged = false`: Applies the visual treatment for a dragged item.
- `bool? expanded`: Reports the current expanded state.
- `String? semanticLabel`: What a screen reader says, over the content's own text.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Whether to take focus when first built.

`ExpressiveListTile.selectable(…)`: One item of a mutually exclusive set (Compose's `ListItem(selected, onClick)`): selected colours and shape, radio semantics. Also takes `required bool selected`. Without `expanded`.

`ExpressiveListTile.toggleable(…)`: An item that is checked or not (Compose's `ListItem(checked, onCheckedChange)`): `onChanged` is told the next value; selected colours and shape while checked, checkbox semantics. Also takes `required bool value`, `required ValueChanged<bool>? onChanged`. Without `onTap`, `expanded`.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
    child: ExpressiveListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
