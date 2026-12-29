# Avatar group: `NeumorphicAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`NeumorphicAvatar`](avatar.md) for one person.
- [`NeumorphicListTile`](list-row.md) when people need the names.

## How it is made

`NeumorphicAvatarGroup(faces, …)`

- `List<NeumorphicFace> faces`: The people, in display order.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `int most = 4`: The maximum number of individual avatars displayed.
- `int? total`: The complete count when only some portraits have been loaded.
- `double size = 36`: The diameter of each avatar in logical pixels.
- `String? semanticLabel`: The text identifying this item or control.
- `VoidCallback? onPressed`: Opens the people behind the group. Null shows the group without a press.

## Its pieces

`NeumorphicFace(initials, …)`

- `String initials`: The initials shown when no usable image is available.
- `String? name`: The full accessible name; null falls back to initials.
- `ImageProvider<Object>? image`: The optional image provider; failed images fall back to initials.

Used with it: [`NeumorphicButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicAvatarGroup(
            [
              const NeumorphicFace('AL', name: 'Ana Lee'),
              const NeumorphicFace('JR', name: 'Jo Ray'),
              if (invited) const NeumorphicFace('KY', name: 'Kim Yu'),
            ],
            most: 2,
            semanticLabel: 'Reviewers',
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    );
  }
}
```
