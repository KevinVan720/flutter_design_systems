# Swipe actions: `Fluent2SwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showFluent2ActionSheet`](action-sheet.md) for more commands, or longer names.
- [`Fluent2Menu`](menu.md) for commands behind a button people can see.

## How it is made

`Fluent2SwipeActions(…)`

- `required Widget child`: Supplies the content inside the component.
- `List<Fluent2SwipeAction> leading = const []`: The acts a drag toward the end shows, the first nearest the edge.
- `List<Fluent2SwipeAction> trailing = const []`: The acts a drag toward the start shows, the first nearest the edge.
- `bool fullSwipe = false`: Whether a drag past 60% of the row does its edge's first act.
- `bool initiallyOpen = false`: Starts the row with its actions revealed.

## Its pieces

`Fluent2SwipeAction(…)`

- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `required String label`: The word, and what a screen reader calls the act.
- `required Widget icon`: The act's glyph.
- `required VoidCallback onPressed`: Called when the act is pressed or swiped through.
- `Fluent2Tone tone = Fluent2Tone.informative`: The act's colour.

Used with it: [`Fluent2Button`](button.md), [`Fluent2ListItem`](list-row.md).

## Archive a note

Reveal Archive from the trailing side of the Route note row. Archive it and use Restore note to bring it back.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        ? Fluent2Button(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: Text('Restore note'),
          )
        : Fluent2SwipeActions(
            trailing: [
              Fluent2SwipeAction(
                label: 'Archive',
                icon: Icon(Fluent2Icons.archive),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: Fluent2ListItem(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
