# Swipe actions: `LedgerSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`LedgerActionSheet.show`](action-sheet.md) for more commands, or longer names.
- [`LedgerMenu`](menu.md) for commands behind a button people can see.

## How it is made

`LedgerSwipeActions(…)`

- `required Widget child`: Supplies the content inside the component.
- `List<LedgerSwipeAction> leading = const []`: Acts revealed by dragging toward the end edge, the first nearest the start edge.
- `List<LedgerSwipeAction> trailing = const []`: Acts revealed by dragging toward the start edge, the first nearest the end edge.
- `bool initiallyOpen = false`: Starts with the trailing acts shown (the leading ones with none).

## Its pieces

`LedgerSwipeAction(label, …)`

- `String label`: The word on the square, and the name of its custom action.
- `required VoidCallback onPressed`: Called when the action is taken; the row closes as it actions.
- `Widget? icon`: The action's glyph, over its label.
- `LedgerSwipeTone tone = LedgerSwipeTone.plain`: The action's colour.

Used with it: [`LedgerButton`](button.md), [`LedgerRow`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        ? LedgerButton(
            Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : LedgerSwipeActions(
            trailing: [
              LedgerSwipeAction(
                'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: LedgerRow(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
