# Count badge: `KeycapBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`KeycapTag`](tag.md) for a word.
- [`KeycapStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`KeycapBadge(…)`

- `required int count`: The number; null for a dot.
- `String? semanticLabel`: The name for a screen reader, such as "3 new"; null reads the number.

`KeycapBadge.dot(…)`: A small dot without a number, for something new. Without `count`.

Used with it: [`KeycapButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapBadge(count: unread),
        const SizedBox(height: 12),
        KeycapButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
