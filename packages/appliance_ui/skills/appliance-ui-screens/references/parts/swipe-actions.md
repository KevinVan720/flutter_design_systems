# Swipe actions: `ApplianceSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showApplianceActionSheet`](action-sheet.md) for more commands, or longer names.
- [`ApplianceMenu`](menu.md) for commands behind a button people can see.

## How it is made

`ApplianceSwipeActions(…)`

- `required Widget child`: The row.
- `List<ApplianceSwipeAction> startActions = const []`: The keys a swipe toward the end shows.
- `List<ApplianceSwipeAction> endActions = const []`: The keys a swipe toward the start shows.

## Its pieces

`ApplianceSwipeAction(…)`

- `required Widget label`: Its text: a `Text` in the key's lettering (said to a screen reader as the row's action), or any widget as given.
- `required VoidCallback onPressed`: What it does.
- `bool isDestructiveAction = false`: Whether it destroys something: a red key, as Appliance's dialogs mark one.

Used with it: [`ApplianceButton`](button.md), [`ApplianceListTile`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ? ApplianceButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : ApplianceSwipeActions(
            endActions: [
              ApplianceSwipeAction(
                label: Text('Archive'),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: ApplianceListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
