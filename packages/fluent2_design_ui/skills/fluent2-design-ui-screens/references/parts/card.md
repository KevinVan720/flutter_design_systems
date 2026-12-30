# Card: `Fluent2Card`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`Fluent2ListItem`](list-row.md) for many items of the same kind.
- [`Fluent2ListSection`](grouped-list.md) for settings and other rows that belong together.
- [`Fluent2Stat`](stat-tile.md) for a single figure.

## How it is made

`Fluent2Card(…)`

- `required List<Widget> children`: The content, such as `Fluent2CardPreview`, `Fluent2CardHeader`, text and `Fluent2CardFooter`.
- `Fluent2CardAppearance appearance = Fluent2CardAppearance.filled`: How it stands out from the page.
- `Fluent2CardSize size = Fluent2CardSize.medium`: The space around and between the children.
- `Fluent2CardOrientation orientation = Fluent2CardOrientation.vertical`: Whether the children are in a column or a row.
- `VoidCallback? onPressed`: Called when the card is pressed; null makes it a plain surface.
- `bool? selected`: Whether it is selected; null when it can't be selected.
- `ValueChanged<bool>? onSelected`: Called with the new value of `selected`; null disables a card that has one.
- `String? semanticLabel`: The name for a screen reader; when null, the text inside.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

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
