# Avatar: `Fluent2Avatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`Fluent2AvatarGroup`](avatar-group.md) for several people.
- [`Fluent2Image`](media.md) for a picture of anything else.

## How it is made

`Fluent2Avatar(…)`

- `String? name`: Names the person and supplies the fallback initials where supported.
- `String? initials`: Sets the letters shown when a photo is unavailable.
- `ImageProvider<Object>? image`: Supplies the photo when one is available. The component uses its fallback otherwise.
- `double size = 32`: The side, in pixels (Fluent's 16, 20, 24, 28, 32, 36, 40, 48, 56, 64, 72, 96, 120 or 128).
- `Fluent2AvatarShape shape = Fluent2AvatarShape.circular`: Chooses the outline of the component.
- `Fluent2AvatarColor color = Fluent2AvatarColor.neutral`: Overrides the component’s colour.
- `Fluent2Presence? presence`: Adds a presence indicator to the avatar.
- `bool selected = false`: The brand ring of a person who is active (speaking, sharing).
- `VoidCallback? onPressed`: Handles activation when the component is interactive.
- `String? semanticLabel`: Supplies the accessible name for the avatar or its action.
- `Widget? icon`: Supplies the component’s icon.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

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
