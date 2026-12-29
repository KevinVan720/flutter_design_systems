# Count badge: `RetroDesktopBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`RetroDesktopTag`](tag.md) for a word.
- [`RetroDesktopStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`RetroDesktopBadge(count, …)`

- `int count`: The count displayed by this part.
- `String? semanticLabel`: The visible or accessible name of this part.
- `Widget? child`: The widget displayed inside this part.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Inbox'),
          const SizedBox(height: 12),
          RetroDesktopBadge(unread, semanticLabel: '$unread unread messages'),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
            onPressed: () =>
                setState(() => unread = unread == 0 ? 3 : unread - 1),
          ),
        ],
      ),
    ),
  );
}
```
