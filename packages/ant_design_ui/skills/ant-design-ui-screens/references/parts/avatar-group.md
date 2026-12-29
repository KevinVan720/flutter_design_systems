# Avatar group: `AntAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`AntAvatar`](avatar.md) for one person.
- [`AntListItem`](list-row.md) when people need the names.

## How it is made

`AntAvatarGroup(…)`

- `required List<Widget> children`: The avatars; the group gives them their size and their shape.
- `int? max`: The most that show; the rest become a number after them.
- `AntSize size = AntSize.middle`: How wide each is, as an `AntAvatar.size`.
- `double? dimension`: How wide each is, where `size` does not fit.
- `bool square = false`: Whether they are rounded squares.
- `String? semanticLabel`: What a screen reader says in place of them all.

## Its pieces

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntAvatar`](avatar.md), [`AntButton`](icon-button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                AntAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
