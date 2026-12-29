# Swipe actions: `WeSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showWeActionSheet`](action-sheet.md) for more commands, or longer names.
- [`WeMenu`](menu.md) for commands behind a button people can see.

## How it is made

`WeSwipeActions(…)`

- `required Widget child`: The row.
- `List<RawSwipeAction> startActions = const []`: The actions a swipe towards the reading end shows, from the row's edge.
- `List<RawSwipeAction> endActions = const []`: The actions a swipe towards the reading start shows, from the row's edge.
- `bool fullSwipe = false`: Whether a long swipe runs the outermost action.
- `WeSwipeActionsController? controller`: Opens and closes it from outside.
- `ValueChanged<bool>? onOpenChanged`: Called when it opens or closes.

Used with it: [`WeButton`](button.md), [`WeListGroup`](grouped-list.md), [`WeListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        ? WeButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : WeListGroup(
            children: [
              WeSwipeActions(
                endActions: [
                  WeSwipeAction(
                    label: 'Archive',
                    onPressed: () => setState(() => archived = true),
                  ),
                ],
                child: WeListTile(
                  title: const Text('Route note'),
                  subtitle: Text(read ? 'Read' : 'Unread'),
                  onTap: () => setState(() => read = !read),
                ),
              ),
            ],
          ),
  );
}
```
