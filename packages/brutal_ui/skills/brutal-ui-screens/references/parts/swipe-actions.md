# Swipe actions: `BrutalSwipeRow`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showBrutalActionSheet`](action-sheet.md) for more commands, or longer names.
- [`BrutalMenu`](menu.md) for commands behind a button people can see.

## How it is made

`BrutalSwipeRow(…)`

- `required Widget child`: The row.
- `List<BrutalSwipeAction> startActions = const []`: Behind the start edge, shown by a swipe toward the end.
- `List<BrutalSwipeAction> endActions = const []`: Behind the end edge, shown by a swipe toward the start.

## Its pieces

`BrutalSwipeAction(…)`

- `required Widget label`: What it says.
- `required VoidCallback onPressed`: What it does; the row closes after.
- `Widget? icon`: An icon over the label.
- `bool isDestructiveAction = false`: Whether it destroys: drawn in the danger colour.

Used with it: [`BrutalButton`](button.md), [`BrutalListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        ? BrutalButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : BrutalSwipeRow(
            endActions: [
              BrutalSwipeAction(
                label: Text('Archive'),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: BrutalListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
