# Avatar group: `GlossAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`GlossAvatar`](avatar.md) for one person.
- [`GlossListTile`](list-row.md) when people need the names.

## How it is made

`GlossAvatarGroup(…)`

- `required List<GlossAvatar> avatars`: The avatars.
- `int max = 4`: How many are shown before the rest are counted.
- `double size = 40`: Each one's size.

Used with it: [`GlossAvatar`](avatar.md), [`GlossButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossAvatarGroup(
            max: 2,
            avatars: [for (final name in names) GlossAvatar(name: name)],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    );
  }
}
```
