# Swipe actions: `ExpressiveSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`ExpressiveMenu`](menu.md) for commands behind a button people can see.

## How it is made

`ExpressiveSwipeActions(…)`

- `required Widget child`: The row.
- `List<ExpressiveSwipeAction> leading = const <ExpressiveSwipeAction>[]`: Actions at the start edge, outermost first.
- `List<ExpressiveSwipeAction> trailing = const <ExpressiveSwipeAction>[]`: Actions at the end edge, outermost first.
- `bool allowsFullSwipe = false`: Whether a swipe across the whole row runs the outermost action.

## Its pieces

`ExpressiveSwipeAction(…)`

- `required Widget label`: What the action is called: its tooltip and screen-reader label.
- `required Widget icon`: Its glyph (one of `ExpressiveSymbols`).
- `required VoidCallback onPressed`: What it does; the row closes after.
- `bool emphasized = false`: The row's main action: `primary` on a 16dp-cornered container (`ExpressiveRevealListTokens` action button), not the round `secondaryContainer` one.
- `bool isDestructiveAction = false`: A destructive action: `error` colours on the emphasized shape.

Used with it: [`ExpressiveListTile`](list-row.md), [`ExpressiveOutlinedButton`](buttons.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});
  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;
  bool read = false;

  void archive() => setState(() => archived = true);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: archived
          ? ExpressiveOutlinedButton(
              child: Text('Restore note'),
              onPressed: () => setState(() {
                archived = false;
                read = false;
              }),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExpressiveSwipeActions(
                  trailing: [
                    ExpressiveSwipeAction(
                      label: Text('Archive'),
                      icon: Icon(ExpressiveSymbols.archive),
                      onPressed: archive,
                    ),
                  ],
                  child: ExpressiveListTile(
                    title: const Text('Route note'),
                    subtitle: Text(read ? 'Read' : 'Unread'),
                    onTap: () => setState(() => read = !read),
                  ),
                ),
                const SizedBox(height: 12),
                ExpressiveOutlinedButton(
                  onPressed: archive,
                  child: Text('Archive note'),
                ),
              ],
            ),
    ),
  );
}
```
