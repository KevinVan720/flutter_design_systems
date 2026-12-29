# Avatar: `NothingAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`NothingAvatarGroup`](avatar-group.md) for several people.
- [`NothingMedia`](media.md) for a picture of anything else.

## How it is made

`NothingAvatar(…)`

- `required String initials`: Up to three characters: two initials, or a count such as `+12`.
- `ImageProvider<Object>? image`: A picture to show instead of the initials.
- `double size = 36`: The diameter of the avatar.
- `bool active = false`: Whether the person is active now. An active avatar has a green dot.
- `String? semanticLabel`: The person's name, for a screen reader.

Used with it: [`NothingButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingAvatar(initials: ana ? 'AL' : 'JR', semanticLabel: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          NothingButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
