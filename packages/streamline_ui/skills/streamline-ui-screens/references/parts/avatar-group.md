# Avatar group: `StreamlineAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`StreamlineAvatar`](avatar.md) for one person.
- [`StreamlineListTile`](list-row.md) when people need the names.

## How it is made

`StreamlineAvatarGroup(…)`

- `required List<Widget> children`: The avatars, each `size` across.
- `int? max`: How many it shows before the count of the rest; null shows all.
- `double size = 40`: The width of each avatar.
- `double overlap = 8`: How far each covers the next.
- `String? semanticLabel`: The names for a screen reader, as "Ada, Ben and 2 more".

Used with it: [`StreamlineAvatar`](avatar.md), [`StreamlineButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                StreamlineAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
