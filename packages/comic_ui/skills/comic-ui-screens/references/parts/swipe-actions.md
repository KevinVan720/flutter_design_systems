# Swipe actions: `ComicSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showComicActionSheet`](action-sheet.md) for more commands, or longer names.
- [`ComicMenuAnchor`](menu.md) for commands behind a button people can see.

## How it is made

`ComicSwipeActions(…)`

- `required Widget child`: The row.
- `List<RawSwipeAction> startActions = const []`: The commands behind its start edge.
- `List<RawSwipeAction> endActions = const []`: The commands behind its end edge.
- `double actionExtent = 88`: Each command's width.
- `bool fullSwipe = true`: Whether a slide all the way runs the first command.
- `ValueChanged<bool>? onOpenChanged`: Told when the commands show and hide.
- `bool initiallyOpen = false`: Whether the end commands show from the start.

Used with it: [`ComicButton`](button.md), [`ComicListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ? ComicButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : ComicSwipeActions(
            endActions: [
              RawSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: ComicListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              semanticLabel: read ? 'Route note, read' : 'Route note, unread',
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
