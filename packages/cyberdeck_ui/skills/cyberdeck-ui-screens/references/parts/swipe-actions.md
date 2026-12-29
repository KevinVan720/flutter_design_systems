# Swipe actions: `CyberdeckSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showCyberdeckActionSheet`](action-sheet.md) for more commands, or longer names.
- [`CyberdeckMenu`](menu.md) for commands behind a button people can see.

## How it is made

`CyberdeckSwipeActions(…)`

- `required Widget child`: Row content.
- `List<RawSwipeAction> startActions = const []`: Actions revealed from the reading start.
- `List<RawSwipeAction> endActions = const []`: Actions revealed from the reading end.

Used with it: [`CyberdeckButton`](button.md), [`CyberdeckListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';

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
        ? CyberdeckButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : CyberdeckSwipeActions(
            endActions: [
              RawSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: CyberdeckListTile(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
