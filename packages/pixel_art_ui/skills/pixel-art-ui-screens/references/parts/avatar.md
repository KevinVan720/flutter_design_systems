# Avatar: `PixelAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`PixelAvatarGroup`](avatar-group.md) for several people.
- [`PixelMedia`](media.md) for a picture of anything else.

## How it is made

`PixelAvatar(…)`

- `String? initials`: The person's initials, printed on the tile.
- `Widget? child`: A picture in place of the initials.
- `int size = 20`: Its side, in art pixels.
- `int tone = 0`: Which of the design system's tile colours it takes.
- `String? semanticLabel`: The person's name, for a screen reader.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});

  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  bool ana = true;

  @override
  Widget build(BuildContext context) {
    final name = ana ? 'Ana Lee' : 'Jo Ray';
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelAvatar(
            initials: ana ? 'AL' : 'JR',
            tone: ana ? 0 : 1,
            semanticLabel: name,
          ),
          const PixelGapY(6),
          Text(name),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
