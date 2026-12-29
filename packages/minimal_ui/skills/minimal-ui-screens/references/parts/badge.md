# Count badge: `MinimalBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`MinimalTag`](tag.md) for a word.
- [`MinimalStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`MinimalBadge(…)`

- `int? count`: Sets the count displayed by the badge.
- `Widget? child`: Supplies the content inside the component.
- `int max = 99`: Above this the badge reads "max+".
- `MinimalTone tone = MinimalTone.destructive`: Selects the colour treatment for the status.
- `String? semanticLabel`: Names what the badge counts for a screen reader.

## Its pieces

`MinimalTone`: `neutral`, `primary`, `success`, `warning`, `destructive`

Used with it: [`MinimalButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalBadge(
          count: unread,
          semanticLabel: '$unread unread messages',
          child: const Icon(LucideIcons.mail),
        ),
        const SizedBox(height: 12),
        MinimalButton(
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
        ),
      ],
    ),
  );
}
```
