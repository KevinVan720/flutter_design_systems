# Count badge: `TermBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`TermTag`](tag.md) for a word.
- [`TermStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`TermBadge(…)`

- `required int count`: The number.
- `TermTone tone = TermTone.info`: What it means, which sets its colour and the character before the number.
- `int max = 99`: The greatest number that is shown; above it there is a "+", as in "99+".
- `String? semanticLabel`: What is counted, which a screen reader reads after the number.

## Its pieces

`TermTone`: `neutral`, `info`, `success`, `warning`, `error`

Used with it: [`TermButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermBadge(count: unread, semanticLabel: '$unread unread messages'),
        const SizedBox(height: 12),
        TermButton(
          label: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
        ),
      ],
    ),
  );
}
```
