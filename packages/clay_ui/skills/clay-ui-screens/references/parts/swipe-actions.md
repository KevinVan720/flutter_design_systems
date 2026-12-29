# Swipe actions: `ClaySwipeRow`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showClayActionSheet`](action-sheet.md) for more commands, or longer names.
- [`ClayMenu`](menu.md) for commands behind a button people can see.

## How it is made

`ClaySwipeRow(…)`

- `required Widget child`: The row.
- `List<ClaySwipeAction> startActions = const []`: The actions a swipe toward the end shows.
- `List<ClaySwipeAction> endActions = const []`: The actions a swipe toward the start shows.

## Its pieces

`ClaySwipeAction(…)`

- `required Widget label`: Its text.
- `required VoidCallback onPressed`: What it does.
- `Widget? icon`: Its glyph, over the text: an `Icon` or any widget, drawn at the action's icon size in its text colour.
- `bool isDestructiveAction = false`: Whether it destroys something: a danger slab.

Used with it: [`ClayButton`](button.md), [`ClayListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ? ClayButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : ClaySwipeRow(
            endActions: [
              ClaySwipeAction(
                label: Text('Archive'),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: ClayListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
