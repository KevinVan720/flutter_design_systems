# Avatar: `KeycapAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`KeycapAvatarGroup`](avatar-group.md) for several people.
- [`KeycapMedia`](media.md) for a picture of anything else.

## How it is made

`KeycapAvatar(…)`

- `required String name`: The person's name: its initials are printed, and a screen reader hears it.
- `ImageProvider<Object>? image`: A picture of them; the initials show while it loads, if it fails and when there is none.
- `double size = 40`: Its side.
- `double? maxTextScale = 2`: The most the reader's text size grows the avatar, its initials with it.

Used with it: [`KeycapButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapAvatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
