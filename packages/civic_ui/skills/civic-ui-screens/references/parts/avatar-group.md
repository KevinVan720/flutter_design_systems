# Avatar group: `CivicAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`CivicAvatar`](avatar.md) for one person.
- [`CivicListRow`](list-row.md) when people need the names.

## How it is made

`CivicAvatarGroup(…)`

- `required List<String> names`: The people, in order; a screen reader reads every name.
- `Map<String, ImageProvider<Object>> images = const {}`: Pictures by name, where there are any.
- `int max = 3`: How many avatars show before the rest are counted.
- `int? total`: How many there are in all, where the list is a part.
- `double size = 32`: The width and height of an avatar.
- `String Function(List<String>, int)? othersLabel`: Says the people not shown.

Used with it: [`CivicButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:civic_ui/civic_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});
  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  final reviewers = ['Ana Lee', 'Jo Ray'];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      CivicAvatarGroup(names: reviewers),
      Text(reviewers.join(', ')),
      CivicButton.secondary(
        expand: false,
        onPressed: () => setState(
          () => reviewers.contains('Kim Yu')
              ? reviewers.remove('Kim Yu')
              : reviewers.add('Kim Yu'),
        ),
        child: Text(reviewers.contains('Kim Yu') ? 'Remove Kim' : 'Invite Kim'),
      ),
    ],
  );
}
```
