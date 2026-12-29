# List row: `LedgerRow`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`LedgerSlip`](card.md) for an item with more content and actions of its own.
- [`LedgerSection`](grouped-list.md) for rows that belong under one name.
- [`LedgerRegister`](table.md) for comparing several facts of each item.

## How it is made

`LedgerRow(…)`

- `required Widget title`: The row's text, joined to its value by the dot leader.
- `Widget? leading`: A mark before the label (an icon, a monogram).
- `Widget? value`: The value at the line's end, on the leader (a LedgerAmount).
- `Widget? subtitle`: The second line's start text.
- `Widget? trailingSubtitle`: The second line's end text.
- `bool subtitleMonospace = false`: The start text in the monospace type (an account's kind and mask).
- `LedgerTone subtitleTone = LedgerTone.plain`: The colour of the second line's start text.
- `LedgerTone trailingSubtitleTone = LedgerTone.plain`: The colour of the second line's end text.
- `Widget? tag`: A tag after the title (Pending).
- `Widget? trailing`: A mark at the row's end (a chevron, a switch).
- `VoidCallback? onTap`: Makes the whole row one link.
- `bool opensInPlace = false`: Whether `onTap` opens something on this page (a dialog, a sheet, a viewer) rather than going somewhere: a screen reader then hears the row as a button, not a link.
- `String? semanticLabel`: What a screen reader says when the row's text says too little.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

## Its pieces

`LedgerTone`: `plain`, `moneyIn`, `over`, `move`

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
    child: LedgerRow(
      title: Text('Route change'),
      subtitle: Text(read ? 'Read' : 'Unread'),
      onTap: () => setState(() => read = !read),
    ),
  );
}
```
