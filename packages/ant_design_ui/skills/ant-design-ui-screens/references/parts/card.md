# Card: `AntCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`AntListItem`](list-row.md) for many items of the same kind.
- [`AntList`](grouped-list.md) for settings and other rows that belong together.
- [`AntStatistic`](stat-tile.md) for a single figure.

## How it is made

`AntCard(…)`

- `Widget? title`: The title.
- `Widget? extra`: What is at the end of the title's line, such as a link.
- `Widget? cover`: A picture over the whole width.
- `List<Widget> actions = const []`: The actions at the bottom.
- `AntSize size = AntSize.middle`: The size; on a desktop, `AntSize.small` has less space inside.
- `bool bordered = true`: Whether it has a border on a desktop; without one, it has a faint shadow, for a card on a grey page.
- `VoidCallback? onPressed`: Called when pressed; null when the card can't be opened.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node of a card that can be pressed; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `Widget? child`: The content.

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
