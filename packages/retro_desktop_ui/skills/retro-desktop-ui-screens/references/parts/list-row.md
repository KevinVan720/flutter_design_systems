# List row: `RetroDesktopListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`RetroDesktopCard`](card.md) for an item with more content and actions of its own.
- [`RetroDesktopListSection`](grouped-list.md) for rows that belong under one name.
- [`RetroDesktopTable`](table.md) for comparing several facts of each item.

## How it is made

`RetroDesktopListTile(…)`

- `required Widget title`: The heading displayed above the content.
- `Widget? subtitle`: Secondary information displayed with the main content.
- `String? semanticLabel`: The visible or accessible name of this part.
- `Widget? note`: Supporting text shown with the main content.
- `Widget? leading`: Places a widget before the main label.
- `Widget? trailing`: A figure or a RetroDesktopFlag beside the title, held to a share of the row.
- `Widget? figure`: The main figure displayed by this part.
- `Widget? action`: Places a short secondary action beside the row.
- `VoidCallback? onPressed`: The whole row opens something.
- `bool isFirst = false`: Applies the treatment for the first row in a group.
- `bool selected = false`: Whether the part represents the current selection.
- `bool enabled = true`: Controls whether the row accepts input.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

Used with it: [`RetroDesktopSurface`](page.md).

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: RetroDesktopListTile(
        title: Text('Route change'),
        semanticLabel: read ? 'Route change, read' : 'Route change, unread',
        subtitle: Text(read ? 'Read' : 'Unread'),
        onPressed: () => setState(() => read = !read),
      ),
    ),
  );
}
```
