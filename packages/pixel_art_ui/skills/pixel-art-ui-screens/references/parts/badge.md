# Count badge: `PixelBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`PixelStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`PixelBadge(…)`

- `String? label`: The figure or word; none for a pip.
- `Widget? child`: What the badge sits on the corner of.
- `PixelBadgeTone tone = PixelBadgeTone.danger`: What it says: danger for a count that wants attention, or fill, neutral, success, warning, info.
- `PixelIconData? icon`: A glyph before its words.
- `String? semanticLabel`: What a screen reader hears; the label when null.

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
