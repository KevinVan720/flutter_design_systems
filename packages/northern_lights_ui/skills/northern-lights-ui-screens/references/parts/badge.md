# Count badge: `AuroraBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`AuroraTag`](tag.md) for a word.
- [`AuroraStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`AuroraBadge(…)`

- `String? label`: The number or word to show. Null shows a small dot.
- `Widget? child`: The widget the badge sits on, at its top corner.
- `AuroraTone tone = AuroraTone.neutral`: The kind of message: neutral, success, warning or danger.
- `bool active = false`: Whether something is going on now. An active badge lights up.
- `String? semanticLabel`: What a screen reader says for the badge.

## Its pieces

`AuroraTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`AuroraButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraBadge(label: '$unread', semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        AuroraButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
