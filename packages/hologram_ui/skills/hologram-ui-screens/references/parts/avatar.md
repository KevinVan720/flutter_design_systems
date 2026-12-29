# Avatar: `HologramAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`HologramAvatarGroup`](avatar-group.md) for several people.
- [`HologramMedia`](media.md) for a picture of anything else.

## How it is made

`HologramAvatar(…)`

- `String? initials`: One or two letters.
- `Widget? child`: A picture, cut to the disc.
- `double size = 40`: Its diameter.
- `Color? color`: Its light; the palette's when null.
- `String? semanticLabel`: What a screen reader hears: the person's name.

Used with it: [`HologramButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          HologramAvatar(
            initials: name.split(' ').map((w) => w[0]).join(),
            semanticLabel: name,
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(child: Text(name)),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
