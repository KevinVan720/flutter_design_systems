# Card: `CivicSummaryCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`CivicListRow`](list-row.md) for many items of the same kind.
- [`CivicKeyFigure`](stat-tile.md) for a single figure.

## How it is made

`CivicSummaryCard(…)`

- `required Widget title`: The title.
- `required Widget child`: Supplies the content inside the component.
- `List<Widget> actions = const []`: Links at the title's end.

Used with it: [`CivicButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:civic_ui/civic_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});
  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: CivicSummaryCard(
        title: Text('Route note'),
        actions: [
          CivicButton(
            onPressed: () => setState(() => pinned = !pinned),
            child: Text(pinned ? 'Unpin' : 'Pin'),
          ),
        ],
        child: const Text('Meet at the west entrance.'),
      ),
    ),
  );
}
```
