# Avatar: `CyberdeckAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`CyberdeckAvatarGroup`](avatar-group.md) for several people.
- [`CyberdeckMedia`](media.md) for a picture of anything else.

## How it is made

`CyberdeckAvatar(…)`

- `String? initials`: One or two letters.
- `Widget? child`: A picture or an icon in place of the initials.
- `double size = 40`: Its width.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`CyberdeckButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckAvatar(
            initials: name.split(' ').map((w) => w[0]).join(),
            semanticLabel: name,
          ),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
