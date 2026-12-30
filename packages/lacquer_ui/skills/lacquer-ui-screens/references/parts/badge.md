# Count badge: `LacquerBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`LacquerTag`](tag.md) for a word.
- [`LacquerStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`LacquerBadge(…)`

- `required int count`: The number.
- `Widget? child`: What the badge is on; null shows the badge alone.
- `int maxCount = 99`: The largest number it shows.
- `String? semanticLabel`: What a screen reader reads; the number when null.

Used with it: [`LacquerButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inbox'),
        const SizedBox(height: 12),
        LacquerBadge(count: unread),
        const SizedBox(height: 12),
        LacquerButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
