# Card: `SpectrumCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`SpectrumListTile`](list-row.md) for many items of the same kind.
- [`SpectrumList`](grouped-list.md) for settings and other rows that belong together.
- [`SpectrumStat`](stat-tile.md) for a single figure.

## How it is made

`SpectrumCard(…)`

- `Widget? preview`: A picture along the top.
- `double? previewAspectRatio = 3 / 2`: The shape of the `preview`; its own height when null.
- `Widget? title`: The heading of the card.
- `Widget? description`: A line under the heading.
- `Widget? menu`: A button at the end of the title's line, usually a menu.
- `Widget? footer`: Buttons or small facts at its foot.
- `Widget? child`: Other content.
- `SpectrumSize size = SpectrumSize.m`: How large it is.
- `SpectrumCardDensity density = SpectrumCardDensity.regular`: How much room it leaves round its words.
- `SpectrumCardVariant variant = SpectrumCardVariant.primary`: White, a shade darker, only an edge, or no box at all.
- `VoidCallback? onPressed`: Called when the card is pressed. Without it the card is not a button.
- `bool isSelected = false`: Whether it is chosen. A chosen card has a black edge.
- `ValueChanged<bool>? onSelectedChanged`: Called with whether it is chosen, as its box is pressed, or the card itself where it has no `onPressed`.
- `String? semanticLabel`: What a screen reader says in place of its words.
- `FocusNode? focusNode`: Its focus where it is pressed; its own when null.
- `WidgetStatesController? statesController`: Its states where it is pressed, to read or to set.

## Its pieces

`SpectrumButtonVariant`: `primary`, `secondary`, `accent`, `negative`, `premium`, `genai`

`SpectrumCardDensity`: `compact`, `regular`, `spacious`

`SpectrumCardVariant`: `primary`, `secondary`, `tertiary`, `quiet`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

Used with it: [`SpectrumButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      child: SpectrumCard(
        title: const Text('Route note'),
        description: const Text('Meet at the west entrance.'),
        footer: SpectrumButton(
          variant: SpectrumButtonVariant.secondary,
          onPressed: () => setState(() => pinned = !pinned),
          child: Text(pinned ? 'Unpin' : 'Pin'),
        ),
      ),
    ),
  );
}
```
