# List row: `KeycapListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`KeycapCard`](card.md) for an item with more content and actions of its own.
- [`KeycapListGroup`](grouped-list.md) for rows that belong under one name.
- [`KeycapTable`](table.md) for comparing several facts of each item.

## How it is made

`KeycapListTile(…)`

- `required Widget title`: The row's text.
- `Widget? subtitle`: A supporting line.
- `Widget? leading`: An icon at its start.
- `Widget? trailing`: A control at its end (a switch, a checkbox).
- `Widget? trailingText`: A value at its end, printed on the row (a time, a count, a status such as "Just now"): read, not pressed.
- `Widget? value`: The value a row that opens a choice holds ("Inbox", "Every minute"), printed on a small alpha cap at its end (`KeycapValueCap`) that goes down as the row is pressed.
- `VoidCallback? onTap`: Called when the row is pressed; null for a row that is only read.
- `bool selected = false`: Whether the row is the chosen one (the note open beside the list).
- `bool? showChevron`: Whether a chevron says the row opens something; by onTap when null.
- `bool isDestructiveAction = false`: Whether pressing it destroys something.
- `bool enabled = true`: Whether the row is on.
- `int? maxTitleLines`: The most lines `title` wraps to; when null, one (cut with an ellipsis, as the subtitle is), and two once the reader has made text larger, so large words still read.
- `int maxSubtitleLines = 1`: The most lines `subtitle` wraps to.
- `String? semanticLabel`: What a screen reader says for the row, when its text is not enough.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
    child: KeycapListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
