# Avatar group: `ExpressiveAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`ExpressiveAvatar`](avatar.md) for one person.
- [`ExpressiveListTile`](list-row.md) when people need the names.

## How it is made

`ExpressiveAvatarGroup(…)`

- `required List<ExpressiveAvatarGroupMember> members`: The members, in order; the first at the start.
- `int? total`: Sets the total number of people, including those without a visible avatar.
- `int max = 4`: How many avatars show before the count.
- `ExpressiveAvatarSize size = ExpressiveAvatarSize.small`: The avatars' size.
- `String? semanticLabel`: What a screen reader says for the pile.

## Its pieces

`ExpressiveAvatarGroupMember(name, …)`

- `String name`: Their name as the app shows it.
- `ImageProvider<Object>? image`: Their picture.

`ExpressiveAvatarSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveAvatarGroup(
            max: 2,
            members: [
              for (final name in names) ExpressiveAvatarGroupMember(name),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          ExpressiveOutlinedButton(
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    );
  }
}
```
