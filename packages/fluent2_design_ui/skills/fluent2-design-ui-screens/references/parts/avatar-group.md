# Avatar group: `Fluent2AvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`Fluent2Avatar`](avatar.md) for one person.
- [`Fluent2ListItem`](list-row.md) when people need the names.

## How it is made

`Fluent2AvatarGroup(…)`

- `required List<Fluent2AvatarPerson> people`: The people, in order.
- `int max = 4`: Limits the number of visible avatars before the overflow count.
- `double size = 32`: Each avatar's side, in pixels.
- `Fluent2AvatarGroupLayout layout = Fluent2AvatarGroupLayout.stack`: Stacked or spread.
- `VoidCallback? onPressed`: Handles activation when the component is interactive.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

## Its pieces

`Fluent2AvatarGroupLayout`: `stack`, `spread`

`Fluent2AvatarPerson(name, …)`

- `String name`: The person's name, for the initials and for a screen reader.
- `ImageProvider<Object>? image`: The person's picture; the initials when null.
- `String? initials`: The letters to show; taken from `name` when null.

Used with it: [`Fluent2Button`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2AvatarGroup(
            max: 2,
            people: [for (final name in names) Fluent2AvatarPerson(name)],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
