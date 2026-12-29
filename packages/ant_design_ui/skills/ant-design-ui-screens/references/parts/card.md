# Card: `AntCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`AntListItem`](list-row.md) for many items of the same kind.
- [`AntList`](grouped-list.md) for settings and other rows that belong together.
- [`AntStatistic`](stat-tile.md) for a single figure.

## How it is made

`AntCard(…)`

- `Widget? title`: Its name.
- `Widget? extra`: What stands at the end of the title's line.
- `Widget? cover`: A picture over its whole width.
- `List<Widget> actions = const []`: What can be done with it, across its foot.
- `AntSize size = AntSize.middle`: How much room it leaves: `AntSize.small` for one among many.
- `bool bordered = true`: Whether a line is round it; a faint shadow otherwise, for one on a grey page.
- `VoidCallback? onPressed`: Called on a press; null for a card that is not pressed.
- `String? semanticLabel`: What a screen reader calls it, before what is on it.
- `FocusNode? focusNode`: Its focus where it is pressed; its own when null.
- `WidgetStatesController? statesController`: Its states where it is pressed, to read or to set.
- `Widget? child`: What belongs to it.

## Its pieces

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntLink`](link.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      child: AntCard(
        title: const Text('Route note'),
        extra: AntLink(
          onPressed: () => setState(() => pinned = !pinned),
          child: Text(pinned ? 'Unpin' : 'Pin'),
        ),
        child: const Text('Meet at the west entrance.'),
      ),
    ),
  );
}
```
