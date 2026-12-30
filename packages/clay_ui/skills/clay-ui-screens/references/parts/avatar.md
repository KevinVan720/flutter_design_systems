# Avatar: `ClayAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`ClayAvatarGroup`](avatar-group.md) for several people.
- [`ClayMedia`](media.md) for a picture of anything else.

## How it is made

`ClayAvatar(…)`

- `required String name`: The name, for the initials and for a screen reader.
- `ImageProvider<Object>? image`: The picture; null shows the initials.
- `double size = 40`: The width and height.
- `ClayTint? tint`: The colour behind the initials; null chooses one by the `name`.

## Its pieces

`ClayTint`: `peach`, `butter`, `mint`, `sky`, `lilac`, `rose`

Used with it: [`ClayButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayAvatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          ClayButton(
            child: Text('Switch reviewer'),
            onPressed: () => setState(() => ana = !ana),
          ),
        ],
      ),
    );
  }
}
```
