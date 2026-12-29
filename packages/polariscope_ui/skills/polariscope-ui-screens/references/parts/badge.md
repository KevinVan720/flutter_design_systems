# Count badge: `PolariscopeBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`PolariscopeTag`](tag.md) for a word.
- [`PolariscopeStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`PolariscopeBadge(…)`

- `String? label`: The count or word; null shows a dot.
- `Widget? child`: What the badge sits on, at its top end corner.
- `PolariscopeTone tone = PolariscopeTone.danger`: The ink: danger by default, or neutral, info, success or warning.
- `String? semanticLabel`: What the badge says to a screen reader.

## Its pieces

`PolariscopeTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`PolariscopeButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeBadge(label: '$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        PolariscopeButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
