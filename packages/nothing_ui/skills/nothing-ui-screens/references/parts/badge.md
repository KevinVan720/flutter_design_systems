# Count badge: `NothingBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`NothingTag`](tag.md) for a word.
- [`NothingStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`NothingBadge(…)`

- `String? label`: The number or word to show. Null shows a small dot.
- `Widget? child`: The widget the badge sits on, at its top corner.
- `NothingTone tone = NothingTone.neutral`: The kind of message: neutral, success, warning or danger.
- `bool active = false`: Whether something is new or going on now. An active badge has the accent colour.
- `String? semanticLabel`: What a screen reader says for the badge.

## Its pieces

`NothingTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`NothingButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        const SizedBox(height: 8),
        NothingBadge(label: '$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        NothingButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
