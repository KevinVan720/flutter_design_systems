# Avatar: `CarbonAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`CarbonAvatarGroup`](avatar-group.md) for several people.
- [`CarbonMedia`](media.md) for a picture of anything else.

## How it is made

`CarbonAvatar(…)`

- `required String name`: Whose it is.
- `ImageProvider<Object>? image`: Their picture; null shows their initials.
- `double? size`: Its side; null: the style's size, else 32.

Used with it: [`CarbonButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonAvatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
