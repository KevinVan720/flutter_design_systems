# Count badge: `StreamlineBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`StreamlineTag`](tag.md) for a word.
- [`StreamlineStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`StreamlineBadge(…)`

- `String? label`: Its text, usually a count; null shows a light.
- `Widget? child`: What it marks; null shows the badge on its own.
- `StreamlineTone tone = StreamlineTone.danger`: Its colour.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## Its pieces

`StreamlineTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`StreamlineButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineBadge(label: '$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        StreamlineButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
