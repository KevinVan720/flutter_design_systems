# Avatar group: `HologramAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`HologramAvatar`](avatar.md) for one person.
- [`HologramListRow`](list-row.md) when people need the names.

## How it is made

`HologramAvatarGroup(…)`

- `required List<Widget> children`: The avatars, each `size` wide.
- `int? max`: The most avatars to show; null shows all.
- `double overlap = 10`: How far they overlap.
- `double size = 40`: The width of each avatar.
- `String? semanticLabel`: The name of the group for a screen reader; null reads each avatar.

Used with it: [`HologramAvatar`](avatar.md), [`HologramButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});

  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  bool invited = false;

  @override
  Widget build(BuildContext context) {
    final names = ['Ana Lee', 'Jo Ray', if (invited) 'Kim Yu'];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HologramAvatarGroup(
            max: 2,
            children: [
              for (final name in names)
                HologramAvatar(
                  initials: name.split(' ').map((w) => w[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
