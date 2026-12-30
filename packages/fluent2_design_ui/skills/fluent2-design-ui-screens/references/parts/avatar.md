# Avatar: `Fluent2Avatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`Fluent2AvatarGroup`](avatar-group.md) for several people.
- [`Fluent2Image`](media.md) for a picture of anything else.

## How it is made

`Fluent2Avatar(…)`

- `String? name`: The person's or the group's name, for the initials and for a screen reader.
- `String? initials`: The letters to show; taken from `name` when null.
- `ImageProvider<Object>? image`: The picture; when null, or if it can't be loaded, the initials.
- `double size = 32`: The width and height.
- `Fluent2AvatarShape shape = Fluent2AvatarShape.circular`: The shape: a circle for a person, a square for a group or an app.
- `Fluent2AvatarColor color = Fluent2AvatarColor.neutral`: The colour behind the initials.
- `Fluent2Presence? presence`: The person's availability, as a small badge; null shows none.
- `bool selected = false`: Whether it has a ring in the brand colour, as for someone who is speaking.
- `VoidCallback? onPressed`: Called when pressed; without it the avatar is only a picture.
- `String? semanticLabel`: The name for a screen reader when it can be pressed; when null, `name` and `presence`.
- `Widget? icon`: The icon when there is neither a picture nor a name; a person when null, or several for a square avatar.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`Fluent2AvatarColor`: `neutral`, `brand`, `colorful`

`Fluent2AvatarShape`: `circular`, `square`

`Fluent2Presence`: `available`, `away`, `busy`, `doNotDisturb`, `offline`, `outOfOffice`, `blocked`, `unknown`

Used with it: [`Fluent2Button`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});
  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  bool ana = true;
  @override
  Widget build(BuildContext context) {
    final name = ana ? 'Ana Lee' : 'Jo Ray';
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Fluent2Avatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => ana = !ana),
            child: Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
