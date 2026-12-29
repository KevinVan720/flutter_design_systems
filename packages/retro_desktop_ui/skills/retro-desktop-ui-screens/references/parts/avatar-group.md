# Avatar group: `RetroDesktopAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`RetroDesktopAvatar`](avatar.md) for one person.
- [`RetroDesktopListTile`](list-row.md) when people need the names.

## How it is made

`RetroDesktopAvatarGroup(…)`

- `required List<RetroDesktopAvatar> children`: The child widgets in reading order.
- `double spacing = 4`: Space between adjacent items in logical pixels.

Used with it: [`RetroDesktopAvatar`](avatar.md), [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});
  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  bool invited = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RetroDesktopAvatarGroup(
            children: [
              const RetroDesktopAvatar('AL', name: 'Ana Lee'),
              const RetroDesktopAvatar('JR', name: 'Jo Ray'),
              if (invited) const RetroDesktopAvatar('KY', name: 'Kim Yu'),
            ],
          ),
          const SizedBox(height: 12),
          Text(invited ? 'Ana Lee, Jo Ray, Kim Yu' : 'Ana Lee, Jo Ray'),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(invited ? 'Remove Kim' : 'Invite Kim'),
            onPressed: () => setState(() => invited = !invited),
          ),
        ],
      ),
    ),
  );
}
```
