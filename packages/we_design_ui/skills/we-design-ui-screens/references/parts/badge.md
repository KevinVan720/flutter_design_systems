# Count badge: `WeBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`WeTag`](tag.md) for a word.
- [`WeStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`WeBadge(…)`

- `String? label`: The count, in the reader's digits; null for a dot.
- `Widget? child`: What it stands on the corner of.
- `WeTone tone = WeTone.danger`: Its colour: red for what is new, `WeTone.neutral` for a grey one that only counts.
- `String? semanticLabel`: What a screen reader hears in place of `label`. A dot says nothing without it.

## Its pieces

`WeTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`WeButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeBadge(label: '$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        WeButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
