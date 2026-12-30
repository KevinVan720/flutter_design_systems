# Avatar group: `SpectrumAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`SpectrumAvatar`](avatar.md) for one person.
- [`SpectrumListTile`](list-row.md) when people need the names.

## How it is made

`SpectrumAvatarGroup(…)`

- `required List<Widget> children`: The avatars.
- `int? max`: How many avatars show before a `+n`. Null shows them all.
- `double size = 24`: The diameter of each avatar.
- `String? labelText`: A text after the avatars, such as the number of people.
- `String? semanticLabel`: What a screen reader says for the group, such as "4 people".

Used with it: [`SpectrumAvatar`](avatar.md), [`SpectrumButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          SpectrumAvatarGroup(
            max: 2,
            semanticLabel: names.join(', '),
            children: [
              for (final name in names)
                SpectrumAvatar(
                  initials: name.split(' ').map((part) => part[0]).join(),
                  semanticLabel: name,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          SpectrumButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
