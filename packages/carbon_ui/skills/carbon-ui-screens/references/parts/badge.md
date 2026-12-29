# Count badge: `CarbonBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`CarbonTag`](tag.md) for a word.
- [`CarbonStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`CarbonBadge(…)`

- `required int count`: The count.
- `Widget? child`: What it marks; null: the badge alone.
- `int maxCount = 99`: The most it writes before "+".
- `String? semanticLabel`: What a screen reader hears; null: the figure.

Used with it: [`CarbonButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonBadge(count: unread),
        const SizedBox(height: 12),
        CarbonButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
