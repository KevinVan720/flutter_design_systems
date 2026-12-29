# Avatar group: `MinimalAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`MinimalAvatar`](avatar.md) for one person.
- [`MinimalListTile`](list-row.md) when people need the names.

## How it is made

`MinimalAvatarGroup(names, …)`

- `List<String> names`: Whose they are, in order.
- `double? size`: Each circle's outer size, its ring included.
- `int max = 4`: How many avatars show before the rest fold into +N.

Used with it: [`MinimalButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalAvatarGroup(names, max: 2),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    );
  }
}
```
