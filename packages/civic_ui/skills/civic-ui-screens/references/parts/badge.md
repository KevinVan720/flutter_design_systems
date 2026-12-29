# Count badge: `CivicBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`CivicTag`](tag.md) for a word.
- [`CivicKeyFigure`](stat-tile.md) for a figure that matters by itself.

## How it is made

`CivicBadge(…)`

- `required int count`: How many there are; none shows no count.
- `required String noun`: What one of them is, said with the count (“3 messages”).
- `required String nouns`: The plural where adding an s is wrong.
- `Widget? child`: What the count belongs to.
- `bool needsAction = false`: Draws the count in the warning colour, for something to do.
- `int maxCount = 99`: The largest count drawn; more reads as “99+”.

Used with it: [`CivicButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicBadge(
        count: unread,
        noun: 'message',
        nouns: 'messages',
        child: const Text('Inbox'),
      ),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: [
          CivicButton.secondary(
            expand: false,
            onPressed: unread == 0 ? null : () => setState(() => unread--),
            child: const Text('Mark one read'),
          ),
          CivicButton.secondary(
            expand: false,
            onPressed: unread == 0 ? () => setState(() => unread = 3) : null,
            child: const Text('Reset inbox'),
          ),
        ],
      ),
    ],
  );
}
```
