# Count badge: `SketchBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`SketchTag`](tag.md) for a word.
- [`SketchStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`SketchBadge(…)`

- `required int count`: The number.
- `Widget? child`: What it marks; null shows the badge on its own.
- `int maxCount = 99`: The largest number shown.
- `String? semanticLabel`: What a screen reader reads for it, such as "3 new"; null reads what the badge shows.

Used with it: [`SketchButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchBadge(count: unread),
        const SizedBox(height: 12),
        SketchButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
