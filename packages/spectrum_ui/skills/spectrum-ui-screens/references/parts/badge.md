# Count badge: `SpectrumNotificationBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`SpectrumBadge`](tag.md) for a word.
- [`SpectrumStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`SpectrumNotificationBadge(…)`

- `int? count`: The number to show. Null shows a dot.
- `Widget? child`: The widget the badge sits on, at its top corner.
- `SpectrumSize size = SpectrumSize.m`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.
- `String? semanticLabel`: What a screen reader says for the badge.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

Used with it: [`SpectrumButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumNotificationBadge(
          count: unread,
          semanticLabel: '$unread unread',
        ),
        const SizedBox(height: 12),
        SpectrumButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
