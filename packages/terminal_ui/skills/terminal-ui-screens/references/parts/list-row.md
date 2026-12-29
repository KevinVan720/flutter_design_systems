# List row: `TermListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`TermPane`](card.md) for an item with more content and actions of its own.
- [`TermPane`](grouped-list.md) for rows that belong under one name.
- [`TermTable`](table.md) for comparing several facts of each item.

## How it is made

`TermListTile(…)`

- `Widget? leading`: Before the text: a status glyph, a marker, a `TermAvatar`.
- `required Widget title`: The main heading or row label.
- `Widget? subtitle`: Adds supporting text to the row.
- `Widget? trailing`: At the end: a time, a count, a key.
- `VoidCallback? onTap`: Runs when the reader activates the row.
- `bool selected = false`: Whether the row is the chosen one, drawn in inverse video.
- `bool enabled = true`: Whether it takes presses; a disabled row is drawn in the rule's colour.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `String? semanticLabel`: Names the component for a screen reader.
- `int? titleCols`: The cells `leading` and `title` take on a row whose `subtitle` stands beside them; null: three fifths of the row.
- `bool? stacked`: Whether the `subtitle` stands under the `title`, on a row as wide as this one is; null: under it where the row has fewer than `besideCols` cells.
- `bool option = false`: Whether the row is an option in a list a field opens (a `TermSelect`'s): the pointer over it marks it as the keys on it do, its text in the accent, so the row a press would take shows before the press, apart from the chosen one's bar; the keys add the cursor.
- `Widget? action`: A control after the row's end (the row's menu key).

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
    child: TermListTile(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
