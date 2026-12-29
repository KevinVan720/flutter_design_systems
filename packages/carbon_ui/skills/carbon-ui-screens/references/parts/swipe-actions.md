# Swipe actions: `CarbonSwipeRow`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showCarbonActionSheet`](action-sheet.md) for more commands, or longer names.
- [`CarbonMenu`](menu.md) for commands behind a button people can see.

## How it is made

`CarbonSwipeRow(…)`

- `required Widget child`: The row.
- `List<CarbonSwipeAction> startActions = const []`: The actions a swipe from the start shows.
- `List<CarbonSwipeAction> endActions = const []`: The actions a swipe from the end shows.

## Its pieces

`CarbonSwipeAction(…)`

- `required String label`: Its text.
- `required VoidCallback onPressed`: What it does.
- `Widget? icon`: Its glyph, over the text.
- `bool isDestructiveAction = false`: Whether it destroys something: on the danger text colour.

Used with it: [`CarbonButton`](button.md), [`CarbonListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        ? CarbonButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : CarbonSwipeRow(
            endActions: [
              CarbonSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: CarbonListTile(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
