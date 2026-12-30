# Avatar group: `PolariscopeAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`PolariscopeAvatar`](avatar.md) for one person.
- [`PolariscopeListTile`](list-row.md) when people need the names.

## How it is made

`PolariscopeAvatarGroup(…)`

- `required List<Widget> children`: The avatars.
- `int? max`: How many are shown before the rest are counted; all when null.
- `double size = 40`: The width and height of an avatar.
- `double overlap = 7`: How far each covers the next; less where it would cover the initials.
- `String? semanticLabel`: The name for a screen reader, instead of those of the avatars.

Used with it: [`PolariscopeAvatar`](avatar.md), [`PolariscopeButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                PolariscopeAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          PolariscopeButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
