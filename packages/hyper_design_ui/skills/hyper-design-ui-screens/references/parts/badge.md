# Count badge: `HyperBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`HyperTag`](tag.md) for a word.
- [`HyperStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`HyperBadge(…)`

- `String? label`: The number, as text; null shows a dot.
- `Widget? child`: What it is at the corner of; null shows the badge alone.
- `HyperTone tone = HyperTone.neutral`: What it means; it decides the colour.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.

## Its pieces

`HyperTone`: `neutral`, `accent`, `success`, `warning`, `danger`

Used with it: [`HyperButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperBadge(label: '$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        HyperButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
