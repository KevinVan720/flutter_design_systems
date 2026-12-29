# Count badge: `OneBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`OneTag`](tag.md) for a word.
- [`OneStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`OneBadge(…)`

- `String? label`: The number or word to show. Null shows a small dot.
- `Widget? child`: The widget the badge sits on, at its top corner.
- `OneTone tone = OneTone.neutral`: The kind of message: neutral, success, warning or danger.
- `bool active = false`: Whether something is going on now. An active badge has the accent; a neutral one is orange.
- `String? semanticLabel`: What a screen reader says for the badge.

## Its pieces

`OneTone`: `neutral`, `accent`, `success`, `warning`, `danger`

Used with it: [`OneButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneBadge(label: '$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        OneButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
