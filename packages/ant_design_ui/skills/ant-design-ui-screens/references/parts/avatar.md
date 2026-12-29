# Avatar: `AntAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`AntAvatarGroup`](avatar-group.md) for several people.
- [`AntImage`](media.md) for a picture of anything else.

## How it is made

`AntAvatar(…)`

- `Widget? child`: The picture; it fills the disc.
- `String? initials`: One or two letters, where there is no picture.
- `Widget? icon`: The sign where there is neither; a person's outline when null.
- `AntHue? hue`: The colour under the letters or the sign; grey when null.
- `bool square = false`: Whether it is a rounded square: for a team, an agent, a thing.
- `AntSize size = AntSize.middle`: How wide it is: 24, 32 or 40, and on a phone 32, 44 or 56.
- `double? dimension`: How wide it is, where `size` does not fit.
- `String? semanticLabel`: Whose it is, for a screen reader. Where the name stands beside it, leave it out.

## Its pieces

`AntHue`: `red`, `volcano`, `orange`, `gold`, `yellow`, `lime`, `green`, `cyan`, `blue`, `geekblue`, `purple`, `magenta`

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntButton`](icon-button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntAvatar(initials: ana ? 'AL' : 'JR', semanticLabel: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
