# List row: `CivicListRow`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`CivicSummaryCard`](card.md) for an item with more content and actions of its own.
- [`CivicSummaryCard`](grouped-list.md) for rows that belong under one name.
- [`CivicTable`](table.md) for comparing several facts of each item.

## How it is made

`CivicListRow(…)`

- `required Widget title`: The row’s main text.
- `Widget? subtitle`: What else to know, under the title.
- `Widget? leading`: An icon before the label.
- `Widget? trailing`: A status at the end.
- `VoidCallback? onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `bool opensInPlace = false`: Whether `onTap` opens something on this page (a dialog, a sheet, a viewer) rather than going somewhere: a screen reader then hears the row as a button, not a link.
- `bool showRule = true`: Draws a separator below the row.
- `bool showChevron = true`: Whether a row that goes somewhere ends in a chevron.
- `Widget? endIcon`: Replaces the row’s trailing chevron.
- `bool selected = false`: Whether its record is open beside the list.
- `String? semanticLabel`: Names the component for a screen reader.
- `String? semanticValue`: What a row that goes somewhere holds, read after its name ("Current step"); null reads nothing more.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:civic_ui/civic_ui.dart';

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
    child: CivicListRow(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
