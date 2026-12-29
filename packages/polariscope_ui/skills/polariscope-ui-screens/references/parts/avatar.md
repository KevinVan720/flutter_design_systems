# Avatar: `PolariscopeAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`PolariscopeAvatarGroup`](avatar-group.md) for several people.
- [`PolariscopeMedia`](media.md) for a picture of anything else.

## How it is made

`PolariscopeAvatar(…)`

- `String? initials`: Up to three characters (two letters, or a count such as `+12`), shown when there is no `child`.
- `Widget? child`: A picture, usually an `Image`: shown inside the disc's rim.
- `double size = 40`: Its diameter.
- `String? semanticLabel`: Who it is, for a screen reader.

Used with it: [`PolariscopeButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeAvatar(initials: ana ? 'AL' : 'JR', semanticLabel: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          PolariscopeButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
