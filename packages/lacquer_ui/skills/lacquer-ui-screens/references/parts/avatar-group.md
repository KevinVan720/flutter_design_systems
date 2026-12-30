# Avatar group: `LacquerAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`LacquerAvatar`](avatar.md) for one person.
- [`LacquerListTile`](list-row.md) when people need the names.

## How it is made

`LacquerAvatarGroup(…)`

- `required List<LacquerAvatar> avatars`: The avatars.
- `int max = 4`: How many are shown before the rest are counted.
- `double size = 36`: The width and height of an avatar.

Used with it: [`LacquerAvatar`](avatar.md), [`LacquerButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          LacquerAvatarGroup(
            max: 2,
            avatars: [for (final name in names) LacquerAvatar(name: name)],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
