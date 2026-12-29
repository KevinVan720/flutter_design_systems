# Count badge: `NeumorphicBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`NeumorphicTag`](tag.md) for a word.
- [`NeumorphicStatTile`](stat-tile.md) for a figure that matters by itself.

## How it is made

`NeumorphicBadge(count, …)`

- `int count`: The number represented by the badge.
- `String? semanticLabel`: An optional accessible description of the count.
- `int max = 99`: Sets the highest count displayed before the overflow marker.
- `Widget? child`: Optional content carrying the badge.

Used with it: [`NeumorphicButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicBadge(unread, semanticLabel: '$unread unread messages'),
        const SizedBox(height: 12),
        NeumorphicButton(
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
        ),
      ],
    ),
  );
}
```
