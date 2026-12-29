# Avatar: `NeumorphicAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`NeumorphicAvatarGroup`](avatar-group.md) for several people.
- [`NeumorphicMedia`](media.md) for a picture of anything else.

## How it is made

`NeumorphicAvatar(initials, …)`

- `String initials`: The initials shown when no usable image is available.
- `ImageProvider<Object>? image`: Supplies the photo when one is available. The component uses its fallback otherwise.
- `double size = 40`: The avatar diameter in logical pixels.
- `bool selected = false`: Whether this item is selected.
- `String? name`: Names the person and supplies the fallback initials where supported.

Used with it: [`NeumorphicButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicAvatar(ana ? 'AL' : 'JR', name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text('Switch reviewer'),
            onPressed: () => setState(() => ana = !ana),
          ),
        ],
      ),
    );
  }
}
```
