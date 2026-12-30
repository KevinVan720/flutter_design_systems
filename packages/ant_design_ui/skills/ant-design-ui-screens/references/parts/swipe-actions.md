# Swipe actions: `AntSwipeAction`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showAntActionSheet`](action-sheet.md) for more commands, or longer names.
- [`AntDropdown`](menu.md) for commands behind a button people can see.

## How it is made

`AntSwipeAction(…)`

- `List<AntSwipeButton> startActions = const []`: The actions a swipe towards the reading end shows, in reading order.
- `List<AntSwipeButton> endActions = const []`: The actions a swipe towards the reading start shows, in reading order: the last stands at the edge.
- `bool fullSwipe = false`: Whether a long swipe runs the outermost action.
- `AntSwipeActionController? controller`: Opens and closes it from outside.
- `ValueChanged<bool>? onOpenChanged`: Called when it opens or closes.
- `required Widget child`: The row.

## Its pieces

`AntSwipeButton(…)`

- `required String label`: The label, also the name for a screen reader.
- `required VoidCallback onPressed`: Called when it is pressed, and by a full swipe when it is at the edge.
- `bool primary = false`: Whether it has the primary colour; otherwise it is grey.
- `AntHue? hue`: Another colour.
- `bool danger = false`
- `Widget? icon`

Used with it: [`AntButton`](icon-button.md), [`AntListItem`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        ? AntButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : AntSwipeAction(
            endActions: [
              AntSwipeButton(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: AntListItem(
              title: const Text('Route note'),
              description: Text(read ? 'Read' : 'Unread'),
              onPressed: () => setState(() => read = !read),
            ),
          ),
  );
}
```
