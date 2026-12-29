# Swipe actions: `CivicSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showCivicActionSheet`](action-sheet.md) for more commands, or longer names.
- [`CivicMenu`](menu.md) for commands behind a button people can see.

## How it is made

`CivicSwipeActions(…)`

- `required Widget child`: The row the actions belong to.
- `required String menuLabel`: Names the button that holds the actions, for those who do not swipe.
- `List<CivicSwipeAction> startActions = const []`: Actions revealed from the start side.
- `List<CivicSwipeAction> endActions = const []`: Actions revealed from the end side.
- `bool inSight = true`: Keeps a button on the row holding the actions.
- `bool fullSwipe = false`: Runs the outermost action on a long swipe.
- `bool initiallyOpen = false`: Whether it starts with a side open, as a one-time hint that the row swipes.
- `ValueChanged<bool>? onOpenChanged`: Called as a side opens (true) or the row shuts (false).
- `RawSwipeActionsController? controller`: Opens and shuts it from outside; the caller's.

## Its pieces

`CivicSwipeAction(…)`

- `required String label`: What it does, in words: "Archive", "Withdraw".
- `required VoidCallback onPressed`: Runs it.
- `Widget? icon`: A glyph over the text on its background; the text always say it.
- `bool isDestructiveAction = false`: Whether it destroys something: a red background, and a full swipe slides the row away first.

Used with it: [`CivicButton`](button.md), [`CivicListRow`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:civic_ui/civic_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});
  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;

  @override
  Widget build(BuildContext context) => archived
      ? Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const Text('Route note archived'),
            CivicButton.secondary(
              expand: false,
              onPressed: () => setState(() => archived = false),
              child: const Text('Restore note'),
            ),
          ],
        )
      : CivicSwipeActions(
          menuLabel: 'Actions for Route note',
          endActions: [
            CivicSwipeAction(
              label: 'Archive',
              onPressed: () => setState(() => archived = true),
            ),
          ],
          child: const CivicListRow(
            title: Text('Route note'),
            subtitle: Text('Unread'),
          ),
        );
}
```
