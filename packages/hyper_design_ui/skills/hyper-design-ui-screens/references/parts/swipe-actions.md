# Swipe actions: `HyperSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showHyperActionSheet`](action-sheet.md) for more commands, or longer names.
- [`HyperMenu`](menu.md) for commands behind a button people can see.

## How it is made

`HyperSwipeActions(…)`

- `required Widget child`: The row to swipe.
- `List<RawSwipeAction> startActions = const []`: The actions at the start of the row. They show when you swipe towards the end.
- `List<RawSwipeAction> endActions = const []`: The actions at the end of the row. They show when you swipe towards the start.
- `bool fullSwipe = true`: Whether a long swipe runs the outermost action at once.
- `HyperSwipeActionsController? controller`: Opens and closes the actions from your own code.
- `ValueChanged<bool>? onOpenChanged`: Called when the actions open or close.

Used with it: [`HyperButton`](button.md), [`HyperListGroup`](grouped-list.md), [`HyperListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        ? HyperButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : HyperListGroup(
            children: [
              HyperSwipeActions(
                endActions: [
                  HyperSwipeAction(
                    label: 'Archive',
                    onPressed: () => setState(() => archived = true),
                  ),
                ],
                child: HyperListTile(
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
