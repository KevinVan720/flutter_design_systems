# Swipe actions: `HologramSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showHologramActionSheet`](action-sheet.md) for more commands, or longer names.
- [`HologramMenu`](menu.md) for commands behind a button people can see.

## How it is made

`HologramSwipeActions(…)`

- `required Widget child`: The row.
- `List<RawSwipeAction> startActions = const []`: Actions behind the reading start, each a `HologramSwipeAction`.
- `List<RawSwipeAction> endActions = const []`: Actions behind the reading end, each a `HologramSwipeAction`.
- `double actionExtent = 84`: Each action's width.
- `bool fullSwipe = false`: Whether a swipe past most of the row runs the outermost action.
- `ValueChanged<bool>? onOpenChanged`: Called as the row opens and closes.
- `RawSwipeActionsController? controller`: Opens and closes it from outside.

Used with it: [`HologramButton`](button.md), [`HologramListRow`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});

  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;
  bool read = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: archived
        ? HologramButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : HologramSwipeActions(
            endActions: [
              HologramSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: HologramListRow(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
