# Count badge: `PixelBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`PixelStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`PixelBadge(…)`

- `String? label`: The label; null for a dot.
- `Widget? child`: What it is at the corner of; null for a badge by itself.
- `PixelBadgeTone tone = PixelBadgeTone.danger`: The colour.
- `PixelIconData? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## Its pieces

`PixelBadgeTone`: `fill`, `neutral`, `success`, `warning`, `danger`, `info`

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelIconData`](drawn-in-pixels.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        const PixelGapY(6),
        PixelBadge(label: '$unread', semanticLabel: '$unread unread'),
        const PixelGapY(6),
        PixelButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
