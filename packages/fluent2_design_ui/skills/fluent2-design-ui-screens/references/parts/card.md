# Card: `Fluent2Card`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`Fluent2ListItem`](list-row.md) for many items of the same kind.
- [`Fluent2ListSection`](grouped-list.md) for settings and other rows that belong together.
- [`Fluent2Stat`](stat-tile.md) for a single figure.

## How it is made

`Fluent2Card(…)`

- `required List<Widget> children`: Supplies the child widgets in reading order.
- `Fluent2CardAppearance appearance = Fluent2CardAppearance.filled`: Selects the component’s visual treatment.
- `Fluent2CardSize size = Fluent2CardSize.medium`: Selects the size of the component.
- `Fluent2CardOrientation orientation = Fluent2CardOrientation.vertical`: Arranges the card’s content horizontally or vertically.
- `VoidCallback? onPressed`: Handles activation when the component is interactive.
- `bool? selected`: Indicates whether the item is selected.
- `ValueChanged<bool>? onSelected`: Receives the new selection.
- `String? semanticLabel`: Supplies the component’s accessible label.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

## Its pieces

`Fluent2CardAppearance`: `filled`, `filledAlternative`, `outline`, `subtle`

`Fluent2CardOrientation`: `vertical`, `horizontal`

`Fluent2CardSize`: `small`, `medium`, `large`

Used with it: [`Fluent2Button`](button.md), [`Fluent2CardHeader`](page.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      child: Fluent2Card(
        children: [
          const Fluent2CardHeader(
            header: Text('Route note'),
            description: Text('Meet at the west entrance.'),
          ),
          Fluent2Button(
            onPressed: () => setState(() => pinned = !pinned),
            child: Text(pinned ? 'Unpin' : 'Pin'),
          ),
        ],
      ),
    ),
  );
}
```
