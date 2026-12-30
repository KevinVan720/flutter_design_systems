# Avatar: `SpectrumAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`SpectrumAvatarGroup`](avatar-group.md) for several people.
- [`SpectrumMedia`](media.md) for a picture of anything else.

## How it is made

`SpectrumAvatar(…)`

- `Widget? child`: The picture, which fills the circle.
- `String? initials`: Up to three characters: two initials, or a count such as `+12`.
- `SpectrumHue? hue`: The colour behind the `initials`; grey when null.
- `double size = 24`: The diameter of the avatar.
- `String? semanticLabel`: The person's name, for a screen reader.

## Its pieces

`SpectrumHue`: `blue`, `brown`, `celery`, `chartreuse`, `cinnamon`, `cyan`, `fuchsia`, `green`, `indigo`, `magenta`, `orange`, `pink`, `purple`, `red`, `seafoam`, `silver`, `turquoise`, `yellow`

Used with it: [`SpectrumButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          SpectrumAvatar(initials: ana ? 'AL' : 'JR', semanticLabel: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          SpectrumButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
