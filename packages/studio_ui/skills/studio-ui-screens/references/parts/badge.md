# Count badge: `StudioBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`StudioTag`](tag.md) for a word.
- [`StudioStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`StudioBadge(…)`

- `Widget? child`: What it marks; null shows the badge on its own.
- `int? count`: The number; null shows a light.
- `bool show = true`: Whether it shows.
- `String? semanticLabel`: What a screen reader reads for it, as "3 new"; null reads the number.

Used with it: [`StudioButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioBadge(
          count: unread,
          semanticLabel: '$unread unread messages',
          child: const Icon(LucideIcons.mail),
        ),
        const SizedBox(height: 12),
        StudioButton(
          Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
        ),
      ],
    ),
  );
}
```
