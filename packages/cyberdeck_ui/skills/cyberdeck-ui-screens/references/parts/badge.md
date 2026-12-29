# Count badge: `CyberdeckBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`CyberdeckTag`](tag.md) for a word.
- [`CyberdeckStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`CyberdeckBadge(…)`

- `int? count`: Numeric count to display.
- `Widget? label`: Optional custom short text overriding `count`.
- `CyberdeckTagTone tone = CyberdeckTagTone.fill`: Semantic color tone.

## Its pieces

`CyberdeckTagTone`: `neutral`, `info`, `success`, `warning`, `danger`, `fill`

Used with it: [`CyberdeckButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckBadge(count: unread),
        const SizedBox(height: 12),
        CyberdeckButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
