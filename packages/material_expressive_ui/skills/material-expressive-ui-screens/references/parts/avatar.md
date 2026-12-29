# Avatar: `ExpressiveAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`ExpressiveAvatarGroup`](avatar-group.md) for several people.
- [`ExpressiveMedia`](media.md) for a picture of anything else.

## How it is made

`ExpressiveAvatar(…)`

- `required String name`: Names the person and supplies the fallback initials where supported.
- `ImageProvider<Object>? image`: Their photo, as Image.image takes it; the initials show while it loads and when it fails.
- `Widget? icon`: An icon in place of the initials (an entity, an unknown person).
- `ExpressiveAvatarSize size = ExpressiveAvatarSize.medium`: The avatar's size.
- `ExpressiveMediaTone? tone`: Selects the colour treatment for the avatar.
- `ExpressiveMaterialShape? shape`: A library shape mask in place of the circle (a hero moment).

## Its pieces

`ExpressiveAvatarSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

`ExpressiveMaterialShape`: `circle`, `square`, `slanted`, `arch`, `fan`, `arrow`, `semiCircle`, `oval`, `pill`, `triangle`, `diamond`, `clamShell`, `pentagon`, `gem`, `sunny`, `verySunny`, `cookie4Sided`, `cookie6Sided`, `cookie7Sided`, `cookie9Sided`, `cookie12Sided`, `ghostish`, `clover4Leaf`, `clover8Leaf`, `burst`, `softBurst`, `boom`, `softBoom`, `flower`, `puffy`, `puffyDiamond`, `pixelCircle`, `pixelTriangle`, `bun`, `heart`

`ExpressiveMediaTone`: `primary`, `secondary`, `tertiary`

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveAvatar(name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          ExpressiveOutlinedButton(
            child: Text('Switch reviewer'),
            onPressed: () => setState(() => ana = !ana),
          ),
        ],
      ),
    );
  }
}
```
