# Swipe actions: `BacklitSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showBacklitActionSheet`](action-sheet.md) for more commands, or longer names.
- [`BacklitMenu`](menu.md) for commands behind a button people can see.

## How it is made

`BacklitSwipeActions(…)`

- `required Widget child`: The row.
- `List<RawSwipeAction> startActions = const []`: The actions a swipe towards the end shows, at the start.
- `List<RawSwipeAction> endActions = const []`: The actions a swipe towards the start shows, at the end.
- `bool fullSwipe = true`: Whether a long swipe runs the outermost action.
- `BacklitSwipeActionsController? controller`: Opens and closes it from outside.
- `ValueChanged<bool>? onOpenChanged`: Called when it opens or closes.

Used with it: [`BacklitButton`](button.md), [`BacklitListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        ? BacklitButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : BacklitSwipeActions(
            endActions: [
              BacklitSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: BacklitListTile(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
