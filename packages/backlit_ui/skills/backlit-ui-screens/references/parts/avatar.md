# Avatar: `BacklitAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`BacklitAvatarGroup`](avatar-group.md) for several people.
- [`BacklitMedia`](media.md) for a picture of anything else.

## How it is made

`BacklitAvatar(…)`

- `required String initials`: One or two letters, shown until the picture is there.
- `ImageProvider<Object>? image`: A picture, in place of the initials.
- `double size = 38`: Its diameter.
- `bool active = false`: Whether the person is at work: the avatar glows. Say it in words beside it too.
- `String? semanticLabel`: Who it is, for a screen reader.

Used with it: [`BacklitButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitAvatar(initials: ana ? 'AL' : 'JR', semanticLabel: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          BacklitButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
