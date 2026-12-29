# Swipe actions: `MinimalSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showMinimalActionSheet`](action-sheet.md) for more commands, or longer names.
- [`MinimalMenu`](menu.md) for commands behind a button people can see.

## How it is made

`MinimalSwipeActions(…)`

- `required Widget child`: The row — usually a MinimalThemeData.rowHeight row with its own hairline.
- `List<MinimalSwipeAction> leading = const []`: Actions revealed by a drag toward the trailing edge, first nearest the leading edge.
- `List<MinimalSwipeAction> trailing = const []`: Actions revealed by a drag toward the leading edge, first nearest the trailing edge. Each is a MinimalSwipeAction: its label, onPressed, an optional icon, and destructive: true for a delete, drawn in the danger tone.
- `bool allowsFullSwipe = false`: A long swipe past 60 % of the row performs the first action on that edge.
- `bool initiallyOpen = false`: Starts the row with its actions revealed.

## Its pieces

`MinimalSwipeAction(label, …)`

- `String label`: The word under the glyph, and what a screen reader offers as the row's custom action.
- `required VoidCallback onPressed`: Runs it; the row closes after.
- `Widget? icon`: A glyph over the label.
- `bool destructive = false`: The destructive register: the destructive colour, whatever `tone` says.
- `MinimalTone? tone`: The text's colour; null takes the full text colour (the destructive colour for `destructive`).

Used with it: [`MinimalButton`](button.md), [`MinimalListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
        ? MinimalButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : MinimalSwipeActions(
            trailing: [
              MinimalSwipeAction(
                'Archive',
                onPressed: () => setState(() => archived = true),
              ),
              // A delete marks itself destructive: the danger tone and a bin.
              MinimalSwipeAction(
                'Delete',
                icon: Icon(LucideIcons.trash2),
                destructive: true,
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: MinimalListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
