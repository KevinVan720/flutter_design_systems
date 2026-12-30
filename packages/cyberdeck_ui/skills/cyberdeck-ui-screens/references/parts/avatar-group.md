# Avatar group: `CyberdeckAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`CyberdeckAvatar`](avatar.md) for one person.
- [`CyberdeckListTile`](list-row.md) when people need the names.

## How it is made

`CyberdeckAvatarGroup(…)`

- `required List<CyberdeckAvatar> avatars`: The avatars.
- `int overflowCount = 0`: How many more there are; 0 for none.
- `double size = 36`: The size of the one that says how many more there are.
- `double spacing = CyberdeckSpacing.tight`: The space between them, also between two rows.

Used with it: [`CyberdeckAvatar`](avatar.md), [`CyberdeckButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckAvatarGroup(
            avatars: [
              for (final name in names.take(2))
                CyberdeckAvatar(
                  initials: name.split(' ').map((w) => w[0]).join(),
                  semanticLabel: name,
                ),
            ],
            overflowCount: names.length - 2,
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
