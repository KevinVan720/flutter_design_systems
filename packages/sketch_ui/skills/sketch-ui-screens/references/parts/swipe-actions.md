# Swipe actions: `SketchSwipeRow`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showSketchActionSheet`](action-sheet.md) for more commands, or longer names.
- [`SketchMenu`](menu.md) for commands behind a button people can see.

## How it is made

`SketchSwipeRow(…)`

- `required Widget child`: The row.
- `List<SketchSwipeAction> startActions = const []`: The actions a swipe from the start shows.
- `List<SketchSwipeAction> endActions = const []`: The actions a swipe from the end shows.

## Its pieces

`SketchSwipeAction(…)`

- `required String label`: Its text.
- `required VoidCallback onPressed`: What it does.
- `Widget? icon`: Its glyph, over the text.
- `bool isDestructiveAction = false`: Whether it destroys something: on the danger colour.

Used with it: [`SketchButton`](button.md), [`SketchListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        ? SketchButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : SketchSwipeRow(
            endActions: [
              SketchSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: SketchListTile(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
