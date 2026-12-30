# Avatar group: `PixelAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`PixelAvatar`](avatar.md) for one person.
- [`PixelListTile`](list-row.md) when people need the names.

## How it is made

`PixelAvatarGroup(…)`

- `required List<Widget> children`: The avatars.
- `int? max`: How many are shown; the rest are counted.
- `int overlap = 4`: How many art pixels of each are covered by the one before it.
- `int size = 20`: The size of the avatars in art pixels.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`PixelAvatar`](avatar.md), [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});

  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  bool invited = false;

  @override
  Widget build(BuildContext context) {
    final names = ['Ana Lee', 'Jo Ray', if (invited) 'Kim Yu'];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final (i, name) in names.indexed)
                PixelAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  tone: i,
                  semanticLabel: name,
                ),
            ],
          ),
          const PixelGapY(6),
          Text(names.join(', ')),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
